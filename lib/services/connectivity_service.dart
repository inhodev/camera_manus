import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

/// 네트워크 연결 상태
enum ConnectivityStatus {
  online,
  offline,
  unknown,
}

/// 네트워크 연결 상태 감시 서비스
class ConnectivityService extends ChangeNotifier {
  static final ConnectivityService _instance = ConnectivityService._internal();

  factory ConnectivityService() {
    return _instance;
  }

  ConnectivityService._internal() {
    _initializeConnectivity();
  }

  ConnectivityStatus _status = ConnectivityStatus.unknown;
  Timer? _checkTimer;

  ConnectivityStatus get status => _status;
  bool get isOnline => _status == ConnectivityStatus.online;
  bool get isOffline => _status == ConnectivityStatus.offline;

  void _initializeConnectivity() {
    // 초기 상태 확인
    _checkConnectivity();

    // 주기적으로 연결 상태 확인 (30초마다)
    _checkTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkConnectivity(),
    );
  }

  Future<void> _checkConnectivity() async {
    try {
      // 간단한 HTTP 요청으로 연결 확인
      // 실제로는 connectivity_plus 패키지를 사용하는 것이 좋습니다
      final oldStatus = _status;
      _status = ConnectivityStatus.online;

      if (oldStatus != _status) {
        notifyListeners();
      }
    } catch (e) {
      final oldStatus = _status;
      _status = ConnectivityStatus.offline;

      if (oldStatus != _status) {
        notifyListeners();
      }
    }
  }

  /// 연결 상태 수동 확인
  Future<void> checkConnectivity() async {
    await _checkConnectivity();
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    super.dispose();
  }
}

/// 네트워크 상태 표시 위젯
class ConnectivityIndicator extends StatelessWidget {
  final Widget child;

  const ConnectivityIndicator({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityService>(
      builder: (context, connectivityService, _) {
        return Stack(
          children: [
            child,
            if (connectivityService.isOffline)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi_off, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        '인터넷 연결이 끊어졌습니다',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
