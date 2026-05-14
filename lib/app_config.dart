import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const appName = 'CAP Egitim';
  static const appFullName = 'CAP Egitim Teknolojileri';
  static const productionApiBaseUrl = 'https://api.capegitim.com';

  static const _configuredApiBaseUrl = String.fromEnvironment(
    'CAP_API_BASE_URL',
    defaultValue: '',
  );

  static const apiBaseUrl = _configuredApiBaseUrl == ''
      ? (kDebugMode ? 'http://127.0.0.1:4000' : productionApiBaseUrl)
      : _configuredApiBaseUrl;

  // Debug/test builds keep the guided demo flow. Release builds hide it unless
  // it is explicitly enabled for review or staging with --dart-define.
  static const demoMode = bool.fromEnvironment(
    'CAP_DEMO_MODE',
    defaultValue: kDebugMode,
  );
}
