class ObserverLocation {
  final double latitude;
  final double longitude;
  final double elevation; // In meters

  const ObserverLocation({
    required this.latitude,
    required this.longitude,
    this.elevation = 0.0,
  });
}
