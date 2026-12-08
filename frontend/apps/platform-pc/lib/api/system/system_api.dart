import 'package:network/network.dart';

import 'models/system_info.dart';

/// 系统管理域后端的 API 客户端（platform-pc 专用）。
///
/// 用法：
/// ```dart
/// final client = RuoQiNetworkClient(
///   baseUrl: String.fromEnvironment('PLATFORM_API_BASE_URL', defaultValue: 'https://platform.example.com'),
/// );
/// final api = SystemApi(client);
/// ```
class SystemApi {
  const SystemApi(this._client);

  final RuoQiNetworkClient _client;

  /// 获取平台系统信息。
  Future<SystemInfo> getSystemInfo() async {
    final data = await _client.get('/system/info');
    return SystemInfo.fromJson(data as Map<String, dynamic>);
  }
}
