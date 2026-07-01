import 'package:trackiva/src/domain/entities/expense.dart';
import 'package:trackiva/src/domain/entities/trip.dart';

class TripCorrelation {
  const TripCorrelation({
    required this.trip,
    required this.confidence,
    required this.reason,
  });

  final Trip trip;
  final double confidence;
  final String reason;
}

class ExpenseTripCorrelator {
  const ExpenseTripCorrelator();

  TripCorrelation? suggest({
    required Expense expense,
    required List<Trip> candidateTrips,
  }) {
    TripCorrelation? best;
    for (final trip in candidateTrips) {
      final minutesFromTrip =
          _distanceFromWindowMinutes(expense.occurredAt, trip);
      if (minutesFromTrip > 720) continue;

      var score = 1 - (minutesFromTrip / 720);
      if (_categoryLikelyDuringTrip(expense.category)) score += 0.18;
      if (trip.classification == TripClassification.work) score += 0.08;
      score = score.clamp(0, 1);

      final correlation = TripCorrelation(
        trip: trip,
        confidence: double.parse(score.toStringAsFixed(2)),
        reason: 'Prossimita temporale e categoria compatibile',
      );
      if (best == null || correlation.confidence > best.confidence) {
        best = correlation;
      }
    }
    return best;
  }

  int _distanceFromWindowMinutes(DateTime value, Trip trip) {
    if (value.isAfter(trip.startedAt) && value.isBefore(trip.endedAt)) return 0;
    final fromStart = value.difference(trip.startedAt).inMinutes.abs();
    final fromEnd = value.difference(trip.endedAt).inMinutes.abs();
    return fromStart < fromEnd ? fromStart : fromEnd;
  }

  bool _categoryLikelyDuringTrip(ExpenseCategory category) {
    return {
      ExpenseCategory.fuel,
      ExpenseCategory.toll,
      ExpenseCategory.parking,
      ExpenseCategory.barAutogrill,
      ExpenseCategory.electricCharge,
      ExpenseCategory.vignette,
      ExpenseCategory.tunnel,
    }.contains(category);
  }
}
