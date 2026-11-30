import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/settings_provider.dart';

enum NetworkReachability {
  unknown,
  online,
  wakingServer,
  retrying,
  offline,
}

class NetworkStatusState {
  const NetworkStatusState({
    this.reachability = NetworkReachability.unknown,
    this.isChecking = false,
    this.friendlyNotice,
  });

  final NetworkReachability reachability;
  final bool isChecking;
  final String? friendlyNotice;

  bool get isOffline => reachability == NetworkReachability.offline;
  bool get showStatusBanner =>
      reachability == NetworkReachability.offline ||
      reachability == NetworkReachability.wakingServer ||
      reachability == NetworkReachability.retrying;

  NetworkStatusState copyWith({
    NetworkReachability? reachability,
    bool? isChecking,
    String? friendlyNotice,
    bool clearNotice = false,
  }) {
    return NetworkStatusState(
      reachability: reachability ?? this.reachability,
      isChecking: isChecking ?? this.isChecking,
      friendlyNotice:
          clearNotice ? null : (friendlyNotice ?? this.friendlyNotice),
    );
  }
}

/// Checks OS network interfaces (`connectivity_plus`) and backend `/health`
/// status, surfacing friendly states (offline, waking up server, retrying)
/// instead of raw socket/DNS errors.
class NetworkStatusNotifier extends Notifier<NetworkStatusState> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isDisposed = false;

  @override
  NetworkStatusState build() {
    _isDisposed = false;
    _subscribeConnectivity();
    ref.onDispose(() {
      _isDisposed = true;
      try {
        _connectivitySub?.cancel().catchError((_) {});
      } catch (_) {}
    });
    return const NetworkStatusState();
  }

  void _subscribeConnectivity() {
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen(
        (results) {
          if (_isDisposed) return;
          if (_allNone(results)) {
            markOffline(
              'No internet connection detected. Turn on Wi-Fi or mobile data.',
            );
          } else if (state.isOffline) {
            unawaited(checkConnectivity());
          }
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  static bool _allNone(List<ConnectivityResult> results) {
    return results.isEmpty ||
        results.every((r) => r == ConnectivityResult.none);
  }

  /// Checks device network interface first via `connectivity_plus` before
  /// probing `/health`.
  Future<bool> hasDeviceConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return !_allNone(results);
    } catch (_) {
      return true;
    }
  }

  Future<bool> checkConnectivity() async {
    if (state.isChecking) return !state.isOffline;
    state = state.copyWith(isChecking: true);

    final hasInterface = await hasDeviceConnectivity();
    if (_isDisposed) return false;

    if (!hasInterface) {
      state = const NetworkStatusState(
        reachability: NetworkReachability.offline,
        isChecking: false,
        friendlyNotice:
            'You are offline. Enable Wi-Fi or mobile data and tap Retry.',
      );
      return false;
    }

    try {
      state = state.copyWith(
        reachability: NetworkReachability.wakingServer,
        friendlyNotice: 'Checking connection to GRIO cloud backend...',
      );
      final result =
          await ref.read(settingsProvider.notifier).testConnection();
      if (_isDisposed) return false;
      if (result.reachable) {
        state = const NetworkStatusState(
          reachability: NetworkReachability.online,
          isChecking: false,
        );
        return true;
      }

      final hasDns = await _hasInternetAccess();
      if (_isDisposed) return false;
      state = NetworkStatusState(
        reachability: NetworkReachability.offline,
        isChecking: false,
        friendlyNotice: hasDns
            ? 'Server is currently waking up or busy. Your drafts stay safe.'
            : 'No internet connection detected. You can keep editing drafts locally.',
      );
      return false;
    } catch (_) {
      if (_isDisposed) return false;
      state = const NetworkStatusState(
        reachability: NetworkReachability.offline,
        isChecking: false,
        friendlyNotice:
            'Unable to reach server right now. Check connection and tap Retry.',
      );
      return false;
    }
  }

  void markWakingServer([String? notice]) {
    state = state.copyWith(
      reachability: NetworkReachability.wakingServer,
      isChecking: true,
      friendlyNotice: notice ?? 'Waking up GRIO cloud server...',
    );
  }

  void markRetrying(int attempt, int maxAttempts) {
    state = state.copyWith(
      reachability: NetworkReachability.retrying,
      isChecking: true,
      friendlyNotice: 'Retrying connection ($attempt/$maxAttempts)...',
    );
  }

  void markOffline([String? customFriendlyNotice]) {
    state = state.copyWith(
      reachability: NetworkReachability.offline,
      isChecking: false,
      friendlyNotice: customFriendlyNotice ??
          'You are offline. Check Wi-Fi or mobile data and tap Retry.',
    );
  }

  void markOnline() {
    state = const NetworkStatusState(
      reachability: NetworkReachability.online,
      isChecking: false,
    );
  }

  Future<bool> _hasInternetAccess() async {
    try {
      final res = await InternetAddress.lookup('grio-backend.vercel.app')
          .timeout(const Duration(seconds: 3));
      return res.isNotEmpty && res.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}

final networkStatusProvider =
    NotifierProvider<NetworkStatusNotifier, NetworkStatusState>(
  NetworkStatusNotifier.new,
);
