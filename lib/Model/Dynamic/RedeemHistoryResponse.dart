class RedeemHistory {
  final String pointsRedeemed;
  final String purpose;
  final String date;

  RedeemHistory({
    required this.pointsRedeemed,
    required this.purpose,
    required this.date,
  });

  factory RedeemHistory.fromJson(Map<String, dynamic> json) {
    return RedeemHistory(
      pointsRedeemed: json['points_redeemed'] ?? '',
      purpose: json['purpose'] ?? '',
      date: json['date'] ?? '',
    );
  }
}
