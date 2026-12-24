import 'package:material_ui/material_ui.dart';

import 'activity_feed.dart';

/// 访问凭证归属域。
enum AccessCredentialOwner { platform, customer, team }

/// 平台 API Token 与客户侧密钥共用的访问凭证模型。
class AccessCredential {
  AccessCredential({
    required this.id,
    required this.name,
    required this.localName,
    required this.accessKeyId,
    required this.maskedToken,
    required this.scope,
    required this.owner,
    required this.ownerName,
    required this.status,
    required this.createdAt,
    required this.lastUsedAt,
  });

  final String id;

  /// 平台运营视角名称。
  String name;

  /// 客户侧展示名称。
  String localName;

  final String accessKeyId;
  final String maskedToken;
  String scope;
  final AccessCredentialOwner owner;
  final String ownerName;
  String status;
  final String createdAt;
  String lastUsedAt;

  bool get enabled => status == '启用';
}

/// 访问凭证共享状态。平台端与业务端使用同一套模型和操作语义。
///
/// 对应关系：业务端「密钥」↔ 商业运营「API授权 / API令牌」。
class AccessCredentialStore extends ChangeNotifier {
  AccessCredentialStore({
    List<AccessCredential>? initial,
    ConsoleActivityStore? activityStore,
  }) : credentials = List.of(initial ?? initialAccessCredentials),
       activityStore = activityStore ?? ConsoleActivityStore.shared;

  static final AccessCredentialStore shared = AccessCredentialStore();

  final List<AccessCredential> credentials;
  final ConsoleActivityStore activityStore;
  int _sequence = 100;

  List<AccessCredential> forOwner(AccessCredentialOwner owner) {
    return credentials
        .where((credential) => credential.owner == owner)
        .toList(growable: false);
  }

  AccessCredential create({
    required String name,
    required String localName,
    required String scope,
    required AccessCredentialOwner owner,
    required String ownerName,
  }) {
    _sequence++;
    final suffix = (0x7000 + _sequence).toRadixString(16).padLeft(4, '0');
    final credential = AccessCredential(
      id: 'cred_$_sequence',
      name: name.trim(),
      localName: localName.trim().isEmpty ? name.trim() : localName.trim(),
      accessKeyId: 'key_${suffix}7f31',
      maskedToken: owner == AccessCredentialOwner.platform
          ? 'rkp_ops_****$suffix'
          : 'rkp_live_****$suffix',
      scope: scope,
      owner: owner,
      ownerName: ownerName,
      status: '启用',
      createdAt: '刚刚',
      lastUsedAt: '尚未使用',
    );
    credentials.insert(0, credential);
    activityStore.record(
      icon: Icons.vpn_key_outlined,
      title: '创建访问凭证「${credential.localName}」',
      description: credential.ownerName,
      tenantName: _tenantFor(credential),
    );
    notifyListeners();
    return credential;
  }

  void toggle(String id) {
    final credential = credentials.firstWhere((item) => item.id == id);
    credential.status = credential.status == '启用' ? '已禁用' : '启用';
    activityStore.record(
      icon: Icons.vpn_key_outlined,
      title: '访问凭证「${credential.localName}」${credential.status}',
      description: credential.ownerName,
      tenantName: _tenantFor(credential),
    );
    notifyListeners();
  }

  void revoke(String id) {
    final credential = credentials.where((item) => item.id == id).firstOrNull;
    credentials.removeWhere((item) => item.id == id);
    if (credential != null) {
      activityStore.record(
        icon: Icons.key_off_outlined,
        title: '撤销访问凭证「${credential.localName}」',
        description: credential.ownerName,
        tenantName: _tenantFor(credential),
      );
    }
    notifyListeners();
  }

  String _tenantFor(AccessCredential credential) {
    if (credential.owner == AccessCredentialOwner.platform) return '';
    return credential.ownerName.split(' · ').first;
  }
}

final initialAccessCredentials = <AccessCredential>[
  AccessCredential(
    id: 'cred_prod',
    name: '生产环境',
    localName: '团队服务端集成',
    accessKeyId: 'key_7f31c2a8',
    maskedToken: 'rkp_live_****3f2a',
    scope: '客户与订阅只读',
    owner: AccessCredentialOwner.customer,
    ownerName: '星云科技有限公司 · AmieMall',
    status: '启用',
    createdAt: '2024-06-01',
    lastUsedAt: '2026-03-18',
  ),
  AccessCredential(
    id: 'cred_test',
    name: '测试环境',
    localName: '集成测试',
    accessKeyId: 'key_test_9b17f2a4',
    maskedToken: 'rkp_test_****9b17',
    scope: '全量测试',
    owner: AccessCredentialOwner.platform,
    ownerName: '平台商业运营',
    status: '启用',
    createdAt: '2024-06-15',
    lastUsedAt: '2026-03-10',
  ),
  AccessCredential(
    id: 'cred_data_sync',
    name: '数据同步',
    localName: '店铺数据同步',
    accessKeyId: 'key_1d94b6fe',
    maskedToken: 'rkp_live_****c4e8',
    scope: '客户数据读取',
    owner: AccessCredentialOwner.customer,
    ownerName: '星云科技有限公司 · AmieMall',
    status: '已禁用',
    createdAt: '2024-04-02',
    lastUsedAt: '2026-03-01',
  ),
];
