class FareMatrix {
  final int oneSeatFare;
  final int twoSeatsFare;
  final int threeSeatsFare;
  final int fourSeatsFare;
  final int fiveSeatsFare;

  FareMatrix({
    required this.oneSeatFare,
    required this.twoSeatsFare,
    required this.threeSeatsFare,
    required this.fourSeatsFare,
    required this.fiveSeatsFare,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'one_seat_fare': oneSeatFare,
      'two_seats_fare': twoSeatsFare,
      'three_seats_fare': threeSeatsFare,
      'four_seats_fare': fourSeatsFare,
      'five_seats_fare': fiveSeatsFare,
    };
  }

  // Create from JSON
  factory FareMatrix.fromJson(Map<String, dynamic> json) {
    return FareMatrix(
      oneSeatFare: json['one_seat_fare'] as int? ?? 0,
      twoSeatsFare: json['two_seats_fare'] as int? ?? 0,
      threeSeatsFare: json['three_seats_fare'] as int? ?? 0,
      fourSeatsFare: json['four_seats_fare'] as int? ?? 0,
      fiveSeatsFare: json['five_seats_fare'] as int? ?? 0,
    );
  }

  // Get fare per seat based on number of seats
  int getFarePerSeat(int seatCount) {
    switch (seatCount) {
      case 1:
        return oneSeatFare;
      case 2:
        return twoSeatsFare;
      case 3:
        return threeSeatsFare;
      case 4:
        return fourSeatsFare;
      case 5:
        return fiveSeatsFare;
      default:
        return oneSeatFare;
    }
  }

  // Calculate total fare for given seat count
  int calculateTotalFare(int seatCount) {
    return getFarePerSeat(seatCount) * seatCount;
  }

  // Copy with modifications
  FareMatrix copyWith({
    int? oneSeatFare,
    int? twoSeatsFare,
    int? threeSeatsFare,
    int? fourSeatsFare,
    int? fiveSeatsFare,
  }) {
    return FareMatrix(
      oneSeatFare: oneSeatFare ?? this.oneSeatFare,
      twoSeatsFare: twoSeatsFare ?? this.twoSeatsFare,
      threeSeatsFare: threeSeatsFare ?? this.threeSeatsFare,
      fourSeatsFare: fourSeatsFare ?? this.fourSeatsFare,
      fiveSeatsFare: fiveSeatsFare ?? this.fiveSeatsFare,
    );
  }

  // Get discount percentage for bulk booking
  double getDiscountPercentage(int seatCount) {
    if (seatCount <= 1) return 0.0;
    final singleSeatTotal = oneSeatFare * seatCount;
    final actualTotal = calculateTotalFare(seatCount);
    final discount = ((singleSeatTotal - actualTotal) / singleSeatTotal) * 100;
    return discount;
  }

  @override
  String toString() {
    return 'FareMatrix(1: Rs $oneSeatFare, 2: Rs $twoSeatsFare, 3: Rs $threeSeatsFare, 4: Rs $fourSeatsFare, 5: Rs $fiveSeatsFare)';
  }
}
