// 团队项目列表。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../../workspace_store.dart';

class ProjectsTab extends StatefulWidget {
  const ProjectsTab({
    super.key,
    required this.projects,
    required this.onCreate,
    required this.onOpenProject,
  });

  final List<BusinessTeamProjectRecord> projects;
  final VoidCallback onCreate;
  final void Function(BusinessTeamProjectRecord project, String action)
  onOpenProject;

  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {
  final _merchantController = TextEditingController();
  final _platformController = TextEditingController();
  String _merchantQuery = '';
  String _platformQuery = '';
  String _region = '全部地区';
  String _metric = '已授权';

  @override
  void dispose() {
    _merchantController.dispose();
    _platformController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ProjectsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.projects.length > oldWidget.projects.length) {
      _metric = '待授权';
    }
  }

  List<BusinessTeamProjectRecord> get _filteredProjects {
    final merchant = _merchantQuery.trim().toLowerCase();
    final platform = _platformQuery.trim().toLowerCase();
    return widget.projects
        .where((project) {
          final statusMatches = switch (_metric) {
            '已授权' => project.status == '已绑定',
            '待授权' => project.status == '待授权',
            '申请退出' => project.status == '申请退出',
            '已过期' => project.status == '已过期',
            '已拒绝' => project.status == '已拒绝',
            _ => true,
          };
          return statusMatches &&
              (merchant.isEmpty ||
                  project.merchant.toLowerCase().contains(merchant)) &&
              (platform.isEmpty ||
                  project.platform.toLowerCase().contains(platform)) &&
              (_region == '全部地区' || project.region == _region);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final projects = _filteredProjects;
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
                  child: TextField(
                    key: const ValueKey('team-project-merchant-search'),
                    controller: _merchantController,
                    decoration: const InputDecoration(
                      hintText: '商家名称',
                      prefixIcon: Icon(Icons.search_rounded, size: 18),
                    ),
                    onChanged: (value) =>
                        setState(() => _merchantQuery = value),
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: TextField(
                    key: const ValueKey('team-project-platform-search'),
                    controller: _platformController,
                    decoration: const InputDecoration(
                      hintText: '平台名称',
                      prefixIcon: Icon(Icons.search_rounded, size: 18),
                    ),
                    onChanged: (value) =>
                        setState(() => _platformQuery = value),
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('project-region-$_region'),
                    initialValue: _region,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                    ),
                    items: const [
                      DropdownMenuItem(value: '全部地区', child: Text('全部地区')),
                      DropdownMenuItem(value: '加纳', child: Text('加纳')),
                      DropdownMenuItem(value: '英国', child: Text('英国')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _region = value);
                    },
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: RuQiSpacing.lg),
        Wrap(
          spacing: 20,
          runSpacing: RuQiSpacing.xs,
          children: [
            AccountMetric(
              label: '已授权',
              value:
                  '${widget.projects.where((item) => item.status == '已绑定').length}',
              selected: _metric == '已授权',
              onTap: () => setState(() => _metric = '已授权'),
            ),
            AccountMetric(
              label: '待授权',
              value:
                  '${widget.projects.where((item) => item.status == '待授权').length}',
              selected: _metric == '待授权',
              onTap: () => setState(() => _metric = '待授权'),
            ),
            const AccountMetric(label: '申请退出', value: '0'),
            const AccountMetric(label: '已过期', value: '0'),
            const AccountMetric(label: '已拒绝', value: '0'),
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
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '团队项目',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '筛选结果 ${projects.length} 条',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: accountMuted(context)),
                    ),
                  ],
                ),
              ),
              if (projects.isEmpty)
                const AccountEmptyState(
                  icon: Icons.folder_off_outlined,
                  title: '暂无符合条件的团队项目',
                  description: '调整商家、平台、地区或授权状态后重试。',
                )
              else
                for (final (index, project) in projects.indexed)
                  _TeamProjectRow(
                    index: index,
                    project: project,
                    showDivider: index != projects.length - 1,
                    onAction: (action) => widget.onOpenProject(project, action),
                  ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPagination(
          total: projects.length,
          onBatchAction: widget.onCreate,
        ),
      ],
    );
  }
}

class _TeamProjectRow extends StatelessWidget {
  const _TeamProjectRow({
    required this.index,
    required this.project,
    required this.showDivider,
    required this.onAction,
  });

  final int index;
  final BusinessTeamProjectRecord project;
  final bool showDivider;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = accountMuted(context);
    final statusColor = project.status == '已绑定'
        ? accountGreen
        : project.status == '待授权'
        ? accountOrange
        : accountRed;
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
                        project.name,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        project.owner,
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
              project.merchant,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 20,
            child: Text(
              project.platform,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 10,
            child: Text(
              project.region,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 9,
            child: Text(
              project.members,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 10,
            child: AccountStatusDot(label: project.status, color: statusColor),
          ),
          Expanded(
            flex: 5,
            child: PopupMenuButton<String>(
              tooltip: '项目操作',
              icon: Icon(Icons.more_horiz_rounded, size: 18, color: muted),
              onSelected: onAction,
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
