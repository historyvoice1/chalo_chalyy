class CancellationReasons {
  // Driver cancellation reasons
  static const String vehicleIssue = 'Vehicle Issue';
  static const String personalEmergency = 'Personal Emergency';
  static const String routeChanged = 'Route Changed';
  static const String scheduleChanged = 'Schedule Changed';
  static const String other = 'Other';

  // Passenger cancellation reasons
  static const String planChanged = 'Plan Changed';
  static const String foundAlternative = 'Found Alternative';
  static const String emergencyOccurred = 'Emergency Occurred';
  static const String driverIssue = 'Driver Issue';
  static const String priceIssue = 'Price Issue';

  static List<String> get driverReasons => [
    vehicleIssue,
    personalEmergency,
    routeChanged,
    scheduleChanged,
    other,
  ];

  static List<String> get passengerReasons => [
    planChanged,
    foundAlternative,
    emergencyOccurred,
    driverIssue,
    priceIssue,
    other,
  ];

  static List<String> get allReasons => [
    ...driverReasons,
    ...passengerReasons,
  ];
}
