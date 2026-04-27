import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides a stream of bool indicating if the device has an active network connection.
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  
  // Yield initial value
  final initialStatus = await connectivity.checkConnectivity();
  yield initialStatus.contains(ConnectivityResult.mobile) ||
        initialStatus.contains(ConnectivityResult.wifi) ||
        initialStatus.contains(ConnectivityResult.ethernet);

  // Listen to changes
  await for (final status in connectivity.onConnectivityChanged) {
    yield status.contains(ConnectivityResult.mobile) ||
          status.contains(ConnectivityResult.wifi) ||
          status.contains(ConnectivityResult.ethernet);
  }
});
