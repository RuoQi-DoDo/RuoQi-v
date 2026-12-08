import 'package:material_ui/material_ui.dart';

/// 平台控制台中的可切换应用。
enum PlatformConsoleDestination {
  system('系统管理', Icons.admin_panel_settings_outlined),
  operations('租户运营', Icons.dashboard_customize_outlined),
  wms('WMS管理', Icons.warehouse_outlined);

  const PlatformConsoleDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// 左侧导航的一级应用组。
class PlatformApplicationGroup {
  const PlatformApplicationGroup({required this.label, required this.apps});

  final String label;
  final List<PlatformApplicationEntry> apps;
}

/// 菜单板块左侧展示的应用条目。
class PlatformApplicationEntry {
  const PlatformApplicationEntry({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

const platformApplicationGroups = <PlatformApplicationGroup>[
  PlatformApplicationGroup(
    label: 'platform',
    apps: [
      PlatformApplicationEntry(
        id: 'platform-workbench',
        label: '工作台',
        icon: Icons.space_dashboard_outlined,
      ),
      PlatformApplicationEntry(
        id: 'platform-team',
        label: '团队管理',
        icon: Icons.groups_outlined,
      ),
      PlatformApplicationEntry(
        id: 'platform-system',
        label: '系统管理',
        icon: Icons.admin_panel_settings_outlined,
      ),
      PlatformApplicationEntry(
        id: 'platform-operations',
        label: '租户运营',
        icon: Icons.dashboard_customize_outlined,
      ),
      PlatformApplicationEntry(
        id: 'platform-wms',
        label: 'WMS管理',
        icon: Icons.warehouse_outlined,
      ),
    ],
  ),
  PlatformApplicationGroup(
    label: 'business',
    apps: [
      PlatformApplicationEntry(
        id: 'business-workbench',
        label: '工作台',
        icon: Icons.space_dashboard_outlined,
      ),
      PlatformApplicationEntry(
        id: 'business-team',
        label: '团队管理',
        icon: Icons.groups_outlined,
      ),
      PlatformApplicationEntry(
        id: 'business-tos-store',
        label: 'TOS店铺',
        icon: Icons.storefront_outlined,
      ),
    ],
  ),
];

final platformConsoleLabels = <String>[
  for (final app in PlatformConsoleDestination.values) app.label,
];
