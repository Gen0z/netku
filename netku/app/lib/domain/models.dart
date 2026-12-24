class Plan {
  const Plan({
    required this.name,
    required this.speedMbps,
    required this.price,
    required this.activeUntil,
  });

  factory Plan.fromJson(Map<String, dynamic> j) => Plan(
        name: j['name'] as String,
        speedMbps: j['speed_mbps'] as int,
        price: j['price_idr'] as int,
        activeUntil: j['active_until'] as String,
      );

  final String name;
  final int speedMbps;
  final int price;
  final String activeUntil;
}

class Invoice {
  const Invoice({
    required this.id,
    required this.period,
    required this.amount,
    required this.paid,
  });

  factory Invoice.fromJson(Map<String, dynamic> j) => Invoice(
        id: j['id'] as String,
        period: j['period'] as String,
        amount: j['amount'] as int,
        paid: j['paid'] as bool,
      );

  final String id;
  final String period;
  final int amount;
  final bool paid;
}

class Ticket {
  const Ticket({
    required this.id,
    required this.subject,
    required this.description,
    required this.status,
  });

  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
        id: j['id'] as int,
        subject: j['subject'] as String,
        description: j['description'] as String,
        status: j['status'] as String,
      );

  final int id;
  final String subject;
  final String description;
  final String status;
}
