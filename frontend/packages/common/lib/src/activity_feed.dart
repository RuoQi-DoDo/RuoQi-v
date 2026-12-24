import 'package:material_ui/material_ui.dart';

import 'tenant_context.dart';

/// 控制台动态记录。业务端与平台商业运营共用同一套动态流。
///
/// 业务端按当前 [tenantName] 过滤；商业运营查看全租户并在标题中展示租户。
class ConsoleActivityEntry {
  const ConsoleActivityEntry({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.time,
    this.tenantName = '',
  });

  final String id;
  final IconData icon;
  final String title;
  final String description;
  final String time;
  final String tenantName;
}

/// 任务、资质、订阅和客户应用等操作写入的共享动态状态。
class ConsoleActivityStore extends ChangeNotifier {
  ConsoleActivityStore({List<ConsoleActivityEntry>? initial})
    : entries = List.of(initial ?? initialConsoleActivities);

  static final ConsoleActivityStore shared = ConsoleActivityStore();

  final List<ConsoleActivityEntry> entries;
  int _sequence = 100;

  List<ConsoleActivityEntry> entriesForTenant(String tenantName) {
    return entries
        .where((entry) => entry.tenantName == tenantName)
        .toList(growable: false);
  }

  ConsoleActivityEntry record({
    required IconData icon,
    required String title,
    required String description,
    String time = '刚刚',
    String tenantName = '',
  }) {
    _sequence++;
    final entry = ConsoleActivityEntry(
      id: 'activity_$_sequence',
      icon: icon,
      title: title.trim(),
      description: description.trim(),
      time: time,
      tenantName: tenantName.trim(),
    );
    entries.insert(0, entry);
    notifyListeners();
    return entry;
  }
}

const initialConsoleActivities = <ConsoleActivityEntry>[
  ConsoleActivityEntry(
    id: 'activity_initial_member',
    icon: Icons.group_add_outlined,
    title: '陈晓 加入团队',
    description: '已接受邀请并成为项目管理员',
    time: '10 分钟前',
    tenantName: defaultBusinessTenantName,
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_key',
    icon: Icons.vpn_key_outlined,
    title: '团队密钥完成轮换',
    description: '旧密钥已于今天 09:12 失效',
    time: '2 小时前',
    tenantName: defaultBusinessTenantName,
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_role',
    icon: Icons.verified_user_outlined,
    title: '角色权限已更新',
    description: '项目管理员新增“应用配置”权限',
    time: '昨天 17:48',
    tenantName: defaultBusinessTenantName,
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_subscription',
    icon: Icons.storefront_outlined,
    title: 'TospinoMall 店铺审核通过',
    description: 'AmieMall 加纳站点已完成授权',
    time: '2 天前',
    tenantName: defaultBusinessTenantName,
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_lanhai',
    icon: Icons.autorenew_rounded,
    title: '订阅续费申请已提交',
    description: 'TosWMS · 蓝海中心仓',
    time: '1 天前',
    tenantName: '蓝海贸易有限公司',
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_hengxin',
    icon: Icons.verified_user_outlined,
    title: '企业资质材料已更新',
    description: 'Nova Tech Ltd. · 法人证件有效期已核验',
    time: '3 天前',
    tenantName: '恒信金融服务有限公司',
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_chenxi',
    icon: Icons.assignment_outlined,
    title: '新增订阅申请',
    description: 'TosERP · 晨曦教育协同空间',
    time: '4 天前',
    tenantName: '晨曦教育科技有限公司',
  ),
];
