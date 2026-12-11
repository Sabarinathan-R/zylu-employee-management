import 'package:flutter/foundation.dart';

/// Resolves the backend API base URL for the current runtime platform.
///
/// Can be overridden at compile/run time via:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.50:8000/api/v1`
class ApiConfig {
  const ApiConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl.endsWith('/')
          ? _envBaseUrl.substring(0, _envBaseUrl.length - 1)
          : _envBaseUrl;
    }

    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/v1';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator maps 10.0.2.2 to the host machine's localhost.
      return 'http://10.0.2.2:8000/api/v1';
    }

    return 'http://127.0.0.1:8000/api/v1';
  }
}
