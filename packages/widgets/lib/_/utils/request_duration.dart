Future<void> requestDuration(Function callback) async {
  // Create a timer to ensure minimum refresh duration for better UX
  final refreshStart = DateTime.now();

  // Trigger the refresh action
  // Execute the callback function
  await callback();

  // Calculate elapsed time and delay completion if necessary
  final refreshDuration = DateTime.now().difference(refreshStart);
  const minimumRefreshDuration = Duration(milliseconds: 1500);

  if (refreshDuration < minimumRefreshDuration) {
    await Future.delayed(minimumRefreshDuration - refreshDuration);
  }
  return;
}
