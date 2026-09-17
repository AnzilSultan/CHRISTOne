/// Time-of-day greeting for the Home header. Pure so it can be unit tested.
abstract final class HomeGreeting {
  static String forTime(DateTime now) {
    final hour = now.hour;
    if (hour < 5) return 'Good night';
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';
    return 'Good night';
  }
}
