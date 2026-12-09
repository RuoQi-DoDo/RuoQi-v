// 团队项目列表。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';

class ProjectsTab extends StatelessWidget {
  const ProjectsTab({super.key, required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final projects = [
      (
        '我是店铺名称',
        '所有者：AmieMall',
        '深圳市爱米茂科技有限责任公司',
        'TospinoMall · 网店',
        '加纳',
        '3 成员',
        '已绑定',
      ),
      ('我是店铺名称', '所有者：AmieMall', '张*', 'TospinoMall · 网店', '加纳', '3 成员', '已绑定'),
      (
        'TospinoMall · 商城',
        '所有者：AmieMall',
        '不适用',
        'TospinoMall · 商城',
        '加纳',
        '3 成员',
        '已绑定',
      ),
      (
        'TosinoMall · 运营',
        '所有者：AmieMall',
        '不适用',
        'TospinoMall · 运营',
        '加纳',
        '3 成员',
        '已绑定',
      ),
      ('T仓', '所有者：AmieMall', '深圳市爱米茂科技有限责任公司', 'T仓 · 货主', '加纳', '3 成员', '已绑定'),
      ('T仓', '所有者：AmieMall', '不适用', 'T仓 · 供应商', '加纳', '3 成员', '已绑定'),
      ('T仓', '所有者：AmieMall', '不适用', 'T仓 · 仓库', '加纳', '3 成员', '已绑定'),
      ('T仓', '所有者：AmieMall', '不适用', 'T仓 · 运营', '加纳', '3 成员', '已绑定'),
      (
        'TosDeliver · 用户',
        '所有者：AmieMall',
        '不适用',
        'TosDeliver · 用户',
        '加纳',
        '3 成员',
        '已绑定',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth >= 900
                ? (constraints.maxWidth - RuQiSpacing.md * 2) / 3
                : constraints.maxWidth;
            return Wrap(
              spacing: RuQiSpacing.md,
              runSpacing: RuQiSpacing.sm,
              children: [
                SizedBox(
                  width: itemWidth,
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: '商家名称',
                      prefixIcon: Icon(Icons.search_rounded, size: 18),
                    ),
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: '平台名称',
                      prefixIcon: Icon(Icons.search_rounded, size: 18),
                    ),
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: DropdownButtonFormField<String>(
                    initialValue: '地区',
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                    ),
                    items: const [
                      DropdownMenuItem(value: '地区', child: Text('地区')),
                      DropdownMenuItem(value: '加纳', child: Text('加纳')),
                      DropdownMenuItem(value: '英国', child: Text('英国')),
                    ],
                    onChanged: (_) {},
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const Wrap(
          spacing: 20,
          runSpacing: RuQiSpacing.xs,
          children: [
            AccountMetric(label: '已授权', value: '10', selected: true),
            AccountMetric(label: '待授权', value: '1'),
            AccountMetric(label: '申请退出', value: '0'),
            AccountMetric(label: '已过期', value: '0'),
            AccountMetric(label: '已拒绝', value: '0'),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: RuQiSpacing.lg,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                alignment: Alignment.centerLeft,
                child: Text(
                  '团队项目',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              for (final (index, project) in projects.indexed)
                _TeamProjectRow(
                  index: index,
                  project: project,
                  showDivider: index != projects.length - 1,
                ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPagination(total: 12, onBatchAction: onCreate),
      ],
    );
  }
}

class _TeamProjectRow extends StatelessWidget {
  const _TeamProjectRow({
    required this.index,
    required this.project,
    required this.showDivider,
  });

  final int index;
  final (String, String, String, String, String, String, String) project;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = accountMuted(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: 10,
      ),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            flex: 26,
            child: Row(
              children: [
                Icon(
                  index.isEven
                      ? Icons.storefront_outlined
                      : Icons.inventory_2_outlined,
                  size: 17,
                  color: muted,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.$1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        project.$2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 20,
            child: Text(
              project.$3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 20,
            child: Text(
              project.$4,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 10,
            child: Text(
              project.$5,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 9,
            child: Text(
              project.$6,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 10,
            child: AccountStatusDot(label: project.$7, color: accountGreen),
          ),
          Expanded(
            flex: 5,
            child: PopupMenuButton<String>(
              tooltip: '项目操作',
              icon: Icon(Icons.more_horiz_rounded, size: 18, color: muted),
              onSelected: (value) =>
                  showAccountToast(context, '打开 ${project.$1} · $value'),
              itemBuilder: (_) => const [
                PopupMenuItem(value: '管理店铺', child: Text('管理店铺')),
                PopupMenuItem(value: 'Web 商城', child: Text('Web 商城')),
                PopupMenuItem(value: '安卓', child: Text('安卓')),
                PopupMenuItem(value: 'iOS', child: Text('iOS')),
                PopupMenuItem(value: 'H5', child: Text('H5')),
                PopupMenuItem(value: '角色权限', child: Text('角色权限')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
