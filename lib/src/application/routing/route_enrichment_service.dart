import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class RouteEnrichment {
  const RouteEnrichment({
    required this.distanceKm,
    required this.durationMinutes,
    required this.tollDetected,
    required this.tollEstimatedAmount,
    required this.confidence,
    required this.provider,
    this.polyline,
    this.warning,
  });

  factory RouteEnrichment.fromJson(Map<String, dynamic> json) {
    return RouteEnrichment(
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
      tollDetected: json['toll_detected'] as bool? ?? false,
      tollEstimatedAmount: (json['toll_estimated_amount'] as num?)?.toDouble(),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      provider: json['provider'] as String? ?? 'unknown',
      polyline: json['polyline'] as String?,
      warning: json['warning'] as String?,
    );
  }

  final double? distanceKm;
  final int? durationMinutes;
  final bool tollDetected;
  final double? tollEstimatedAmount;
  final double confidence;
  final String provider;
  final String? polyline;
  final String? warning;
}

class RouteEnrichmentService {
  RouteEnrichmentService({http.Client? client})
      : _client = client ?? http.Client();

  static const endpoint = String.fromEnvironment('ROUTE_ENDPOINT');

  final http.Client _client;

  bool get isConfigured => endpoint.isNotEmpty;

  Future<RouteEnrichment> enrich({
    required List<Position> positions,
    required double gpsDistanceKm,
    required double averageSpeedKmh,
  }) async {
    if (positions.length < 2 || !isConfigured) {
      return _fallback(gpsDistanceKm, averageSpeedKmh);
    }

    final response = await _client.post(
      Uri.parse(endpoint),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'points': [
          for (final point in positions)
            {
              'lat': point.latitude,
              'lng': point.longitude,
              'timestamp': point.timestamp.toIso8601String(),
            },
        ],
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return _fallback(gpsDistanceKm, averageSpeedKmh);
    }

    return RouteEnrichment.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  RouteEnrichment _fallback(double gpsDistanceKm, double averageSpeedKmh) {
    final possibleToll = gpsDistanceKm >= 30 && averageSpeedKmh >= 65;
    return RouteEnrichment(
      distanceKm: gpsDistanceKm,
      durationMinutes: null,
      tollDetected: possibleToll,
      tollEstimatedAmount: null,
      confidence: possibleToll ? 0.42 : 0.65,
      provider: 'local_fallback',
      warning: possibleToll
          ? 'Possibile autostrada: serve routing API per stimare pedaggio.'
          : 'Routing API non configurata: usata distanza GPS.',
    );
  }
}
