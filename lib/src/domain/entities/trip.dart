enum TripClassification { work, private, needsReview }

class Trip {
  const Trip({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.startedAt,
    required this.endedAt,
    required this.distanceGpsKm,
    required this.distanceRoutingKm,
    required this.classification,
    this.clientId,
    this.mandateId,
    this.originLabel,
    this.destinationLabel,
    this.notes,
  });

  final String id;
  final String userId;
  final String vehicleId;
  final DateTime startedAt;
  final DateTime endedAt;
  final double distanceGpsKm;
  final double? distanceRoutingKm;
  final TripClassification classification;
  final String? clientId;
  final String? mandateId;
  final String? originLabel;
  final String? destinationLabel;
  final String? notes;

  double get finalDistanceKm => distanceRoutingKm ?? distanceGpsKm;
}
