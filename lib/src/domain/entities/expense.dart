enum ExpenseCategory {
  fuel,
  toll,
  parking,
  restaurant,
  barAutogrill,
  hotel,
  customs,
  vignette,
  tunnel,
  ferry,
  ztl,
  carWash,
  maintenance,
  electricCharge,
  other,
}

enum PaymentMethod { cash, card, telepass, companyCard, unknown }

class Expense {
  const Expense({
    required this.id,
    required this.userId,
    required this.category,
    required this.amount,
    required this.occurredAt,
    required this.confidence,
    this.tripId,
    this.merchantName,
    this.paymentMethod = PaymentMethod.unknown,
  });

  final String id;
  final String userId;
  final ExpenseCategory category;
  final double amount;
  final DateTime occurredAt;
  final double confidence;
  final String? tripId;
  final String? merchantName;
  final PaymentMethod paymentMethod;
}
