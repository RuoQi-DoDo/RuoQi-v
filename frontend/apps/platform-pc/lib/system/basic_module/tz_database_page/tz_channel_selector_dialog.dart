import 'package:material_ui/material_ui.dart';

import 'package:ruoqi_platform_pc/system/shared/channel_selector_dialog.dart';

import 'tz_database_models.dart';

/// 查看并选择时区数据库当前使用的渠道。
Future<String?> showTzDatabaseChannelSelector(
  BuildContext context, {
  required List<TzDataSourceInfo> sources,
  required String selectedCode,
}) {
  return showRuoQiChannelSelectorDialog(
    context,
    title: '更换时区渠道',
    description: '选择后，时区数据库会立即使用该渠道的数据。',
    keyPrefix: 'timezone-database-channel',
    selectedCode: selectedCode,
    options: [
      for (final source in sources)
        RuoQiChannelSelectorOption(
          code: source.code,
          name: source.name,
          subtitle:
              '${source.code} · 版本 ${source.currentVersion} · ${source.timezoneCount} 个时区',
          active: source.isActive,
        ),
    ],
  );
}
