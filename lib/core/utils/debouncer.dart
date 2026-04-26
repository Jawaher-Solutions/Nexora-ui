/// Debounces rapid calls — used for search input.
class Debouncer {
  Debouncer({required this.duration});

  final Duration duration;
  DateTime? _lastCallTime;

  void call(void Function() action) {
    _lastCallTime = DateTime.now();
    final callTime = _lastCallTime!;
    Future.delayed(duration, () {
      if (_lastCallTime == callTime) action();
    });
  }
}
