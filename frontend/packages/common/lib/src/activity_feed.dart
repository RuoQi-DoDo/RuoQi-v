import 'package:material_ui/material_ui.dart';

/// 控制台动态记录。业务端与平台商业运营共用同一套动态流。
class ConsoleActivityEntry {
  const ConsoleActivityEntry({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.time,
  });

  final String id;
  final IconData icon;
  final String title;
  final String description;
  final String time;
}

/// 任务、资质、订阅和客户应用等操作写入的共享动态状态。
class ConsoleActivityStore extends ChangeNotifier {
  ConsoleActivityStore({List<ConsoleActivityEntry>? initial})
    : entries = List.of(initial ?? initialConsoleActivities);

  static final ConsoleActivityStore shared = ConsoleActivityStore();

  final List<ConsoleActivityEntry> entries;
  int _sequence = 100;

  ConsoleActivityEntry record({
    required IconData icon,
    required String title,
    required String description,
    String time = '刚刚',
  }) {
    _sequence++;
    final entry = ConsoleActivityEntry(
      id: 'activity_$_sequence',
      icon: icon,
      title: title.trim(),
      description: description.trim(),
      time: time,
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
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_key',
    icon: Icons.vpn_key_outlined,
    title: '团队密钥完成轮换',
    description: '旧密钥已于今天 09:12 失效',
    time: '2 小时前',
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_role',
    icon: Icons.verified_user_outlined,
    title: '角色权限已更新',
    description: '项目管理员新增“应用配置”权限',
    time: '昨天 17:48',
  ),
  ConsoleActivityEntry(
    id: 'activity_initial_subscription',
    icon: Icons.storefront_outlined,
    title: 'TospinoMall 店铺审核通过',
    description: 'AmieMall 加纳站点已完成授权',
    time: '2 天前',
  ),
];
