String formatMinutes(int minutes) {
  if (minutes <= 0) {
    return 'N/A';
  }

  if (minutes < 60) {
    return '$minutes min';
  }

  final hours = minutes ~/ 60;
  final remainingMinutes = minutes % 60;
  if (remainingMinutes == 0) {
    return '$hours hr';
  }
  return '$hours hr $remainingMinutes min';
}

String formatCalories(int calories) => '$calories kcal';

String formatRating(double rating, int reviewCount) {
  return '${rating.toStringAsFixed(1)} • $reviewCount reviews';
}
