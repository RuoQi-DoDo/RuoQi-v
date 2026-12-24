// 工作区：租户参与的应用与项目。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';
import '../catalog/data/console_catalog.dart';
import '../catalog/models/console_entry.dart';
import '../catalog/widgets/console_app_dialog.dart';
import '../catalog/widgets/console_entry_card.dart';
import '../team/management/team_management_dialog.dart';
import '../workspace_store.dart';
import 'widgets/application_records_view.dart';

class ParticipationPage extends StatefulWidget {
  const ParticipationPage({
    super.key,
    required this.consoleStore,
    this.footer,
    this.onOpenApp,
    this.onOpenBilling,
  });

  final BusinessConsoleStore consoleStore;

  /// 页面底部附加信息。
  final Widget? footer;

  /// URL 路由模式下打开应用；为空时使用内置弹窗。
  final ValueChanged<ConsoleAppEntry>? onOpenApp;

  /// 打开独立计费页面。
  final VoidCallback? onOpenBilling;

  @override
  State<ParticipationPage> createState() => _ParticipationPageState();
}

class _ParticipationPageState extends State<ParticipationPage> {
  String _filter = '全部';
  bool _showApplicationRecords = false;

  @override
  void initState() {
    super.initState();
    _seedStore();
  }

  @override
  void didUpdateWidget(covariant ParticipationPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.consoleStore != widget.consoleStore) {
      _seedStore();
    }
  }

  void _seedStore() {
    final store = widget.consoleStore;
    for (final project in initialProjectEntries) {
      store.projectNames.putIfAbsent(project.id, () => project.title);
      store.projectDescriptions.putIfAbsent(
        project.id,
        () => project.notice.message,
      );
      store.projectMembers.putIfAbsent(project.id, () => {'李明', '陈晓', '王强'});
    }
    for (final app in businessConsoleApps) {
      store.appNames.putIfAbsent(app.id, () => app.title);
      store.appDescriptions.putIfAbsent(app.id, () => app.notice.message);
      store.appPermissions.putIfAbsent(
        app.id,
        () => {'应用查看', '成员管理', '数据导出', '集成配置'},
      );
    }
  }

  ConsoleAppEntry _configuredApp(ConsoleAppEntry app) {
    final store = widget.consoleStore;
    return app.copyWith(
      title: store.appNames[app.id] ?? app.title,
      notice: ConsoleEntryNotice(
        icon: app.notice.icon,
        message: store.appDescriptions[app.id] ?? app.notice.message,
        tone: app.notice.tone,
      ),
    );
  }

  ProjectEntry _configuredProject(ProjectEntry project) {
    final store = widget.consoleStore;
    return project.copyWith(
      title: store.projectNames[project.id] ?? project.title,
      notice: ConsoleEntryNotice(
        icon: project.notice.icon,
        message:
            store.projectDescriptions[project.id] ?? project.notice.message,
        tone: project.notice.tone,
      ),
    );
  }

  List<ProjectEntry> get _projects {
    return [
      for (final project in initialProjectEntries) _configuredProject(project),
    ];
  }

  List<ProjectEntry> get _visibleProjects {
    return switch (_filter) {
      '已订阅' => _projects.where((project) => project.authorized).toList(),
      '待订阅' => _projects.where((project) => !project.authorized).toList(),
      '异常' => _projects.where((project) => project.locked).toList(),
      _ => _projects,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.consoleStore,
      builder: (context, _) {
        final apps = [
          for (final app in businessConsoleApps) _configuredApp(app),
        ];
        final subscribedCount =
            apps.length +
            _projects.where((project) => project.authorized).length;
        final pendingCount = _projects
            .where((project) => !project.authorized)
            .length;
        if (_showApplicationRecords) {
          return ApplicationRecordsView(
            records: widget.consoleStore.applications,
            onBack: () => setState(() => _showApplicationRecords = false),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '我的订阅',
                description: '查看已订阅的应用与项目，管理订阅状态、项目协作和申请记录。',
                actions: [
                  TextButton(
                    key: const ValueKey('open-application-records'),
                    onPressed: () =>
                        setState(() => _showApplicationRecords = true),
                    style: TextButton.styleFrom(
                      foregroundColor: context.accountPrimary,
                    ),
                    child: const Text('申请记录'),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              const AccountSectionTitle(
                title: '我的订阅',
                description: '已订阅的应用和项目会展示在这里；其他应用可从应用市场申请订阅。',
              ),
              const SizedBox(height: RuQiSpacing.md),
              Wrap(
                spacing: RuQiSpacing.xs,
                runSpacing: RuQiSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AccountMetric(
                    label: '已订阅',
                    value: '$subscribedCount',
                    selected: _filter == '已订阅',
                    onTap: () => setState(() => _filter = '已订阅'),
                  ),
                  AccountMetric(
                    label: '待订阅',
                    value: '$pendingCount',
                    selected: _filter == '待订阅',
                    onTap: () => setState(() => _filter = '待订阅'),
                  ),
                  AccountMetric(
                    label: '申请退出',
                    value: '0',
                    selected: _filter == '申请退出',
                    onTap: () => setState(() => _filter = '申请退出'),
                  ),
                  AccountMetric(
                    label: '已过期',
                    value: '0',
                    selected: _filter == '已过期',
                    onTap: () => setState(() => _filter = '已过期'),
                  ),
                  AccountMetric(
                    label: '已拒绝',
                    value: '0',
                    selected: _filter == '已拒绝',
                    onTap: () => setState(() => _filter = '已拒绝'),
                  ),
                  AccountMetric(
                    label: '异常',
                    value: '1',
                    selected: _filter == '异常',
                    onTap: () => setState(() => _filter = '异常'),
                  ),
                  if (_filter != '全部')
                    TextButton(
                      onPressed: () => setState(() => _filter = '全部'),
                      child: const Text('重置'),
                    ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              if (_visibleProjects.isEmpty && businessConsoleApps.isEmpty)
                const AccountPanel(
                  padding: EdgeInsets.zero,
                  child: AccountEmptyState(
                    icon: Icons.layers_outlined,
                    title: '没有符合条件的项目',
                    description: '调整上方筛选条件后重试。',
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 1180
                        ? 3
                        : constraints.maxWidth >= 760
                        ? 2
                        : 1;
                    const gap = RuQiSpacing.md;
                    final cardWidth =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      crossAxisAlignment: WrapCrossAlignment.start,
                      children: [
                        for (final (index, app) in apps.indexed)
                          SizedBox(
                            width: cardWidth,
                            child: ConsoleEntryCard(
                              entry: app,
                              onOpen: () => _openConsoleApp(context, index),
                              onAction: (action) =>
                                  _handleAppAction(context, app, action),
                            ),
                          ),
                        for (final project in _visibleProjects)
                          SizedBox(
                            width: cardWidth,
                            child: ConsoleEntryCard(
                              entry: project,
                              onOpen: () => _openProject(context, project),
                              onAction: (action) => _handleProjectAction(
                                context,
                                project,
                                action,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: RuQiSpacing.xl),
              AccountPanel(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: context.accountPrimary,
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: Text(
                        '项目之间彼此隔离。切换项目后，用户、应用、团队和组织数据会同步切换；'
                        '账号仍使用同一个 AmieMall 主账号登录。',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: accountMuted(context),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.footer case final footer?) ...[
                const SizedBox(height: RuQiSpacing.xl),
                footer,
              ],
            ],
          ),
        );
      },
    );
  }

  void _openConsoleApp(BuildContext context, int initialIndex) {
    final onOpenApp = widget.onOpenApp;
    if (onOpenApp != null) {
      onOpenApp(_configuredApp(businessConsoleApps[initialIndex]));
      return;
    }
    ConsoleAppDialog.show(
      context,
      apps: [for (final app in businessConsoleApps) _configuredApp(app)],
      initialIndex: initialIndex,
      onTeamManagementSelected: () =>
          TeamManagementDialog.show(context, consoleStore: widget.consoleStore),
    );
  }

  void _openProject(BuildContext context, ProjectEntry project) {
    if (project.locked) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('项目暂不可用'),
          content: Text(
            project.authorized ? '当前项目已被平台锁定，请联系团队管理员。' : '项目正在等待授权，授权完成后即可进入。',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('知道了'),
            ),
          ],
        ),
      );
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(project.title),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountInfoRow(
                icon: Icons.domain_outlined,
                title: project.workspace,
                description: '${project.environment} · ${project.edition}',
              ),
              AccountInfoRow(
                icon: Icons.verified_user_outlined,
                title: project.role,
                description: '当前项目角色',
              ),
              AccountInfoRow(
                icon: Icons.groups_outlined,
                title:
                    '${widget.consoleStore.projectMembers[project.id]?.length ?? 3} 名项目成员',
                description: '可在项目菜单中继续调整团队成员',
              ),
              const SizedBox(height: RuQiSpacing.sm),
              Text(
                project.notice.message,
                style: Theme.of(dialogContext).textTheme.bodySmall
                    ?.copyWith(color: accountMuted(dialogContext), height: 1.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('关闭'),
          ),
          AccountPrimaryButton(
            label: '查看账单',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              widget.onOpenBilling?.call();
            },
          ),
        ],
      ),
    );
  }

  void _handleProjectAction(
    BuildContext context,
    ProjectEntry project,
    String action,
  ) {
    switch (action) {
      case '项目设置':
        _editProject(context, project);
        return;
      case '团队成员':
        _showProjectMembers(context, project);
        return;
      case '订阅管理':
        _showProjectSubscription(context, project);
        return;
      default:
        showAccountToast(context, '${project.title} · $action');
        return;
    }
  }

  void _showProjectSubscription(BuildContext context, ProjectEntry project) {
    final subscriptions = widget.consoleStore.subscriptions;
    final subscription = subscriptions.firstWhere(
      (item) =>
          project.title.toLowerCase().contains(item.appName.toLowerCase()) ||
          project.subtitle.toLowerCase().contains(item.appName.toLowerCase()),
      orElse: () => subscriptions.first,
    );
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${project.title} · 订阅管理'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountInfoRow(
                icon: Icons.workspace_premium_outlined,
                title: '${subscription.plan} · ¥${subscription.monthlyPrice}/月',
                description:
                    '${subscription.appName} · ${subscription.seats} 个席位',
              ),
              AccountInfoRow(
                icon: Icons.event_repeat_outlined,
                title: '续费日 ${subscription.renewDate}',
                description: subscription.autoRenew ? '自动续费已开启' : '自动续费已关闭',
              ),
              AccountInfoRow(
                icon: Icons.receipt_long_outlined,
                title: subscription.status,
                description: '账单和扣费记录可在计费页面查看',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('关闭'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _changeSubscriptionPlan(subscription);
            },
            child: const Text('变更套餐'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _renewSubscription(subscription);
            },
            child: const Text('续费'),
          ),
          if (subscription.status != '退订审核中')
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _cancelSubscription(subscription);
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('申请退订'),
            ),
          AccountPrimaryButton(
            label: '查看账单',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              widget.onOpenBilling?.call();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _changeSubscriptionPlan(
    BusinessSubscriptionRecord subscription,
  ) async {
    var plan = subscription.plan;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('变更套餐 · ${subscription.appName}'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${subscription.instanceName} 当前为 ${subscription.plan}'
                  '（¥${subscription.monthlyPrice}/月）',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiSelectField<String>(
                  value: plan,
                  label: '目标套餐',
                  options: const [
                    RuQiSelectOption(value: '基础版', label: '基础版 · ¥499/月'),
                    RuQiSelectOption(value: '专业版', label: '专业版 · ¥999/月'),
                    RuQiSelectOption(value: '旗舰版', label: '旗舰版 · ¥1999/月'),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => plan = value);
                  },
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  '提交后套餐变更将在下一个账期生效，并生成对应账单。',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(plan),
              child: const Text('提交变更'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || result == null || result == subscription.plan) return;
    final price = switch (result) {
      '基础版' => 499,
      '专业版' => 999,
      _ => 1999,
    };
    widget.consoleStore.changeSubscriptionPlan(subscription.id, result, price);
    showAccountToast(context, '${subscription.appName} 套餐变更已提交');
  }

  Future<void> _renewSubscription(
    BusinessSubscriptionRecord subscription,
  ) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '确认续费',
      message:
          '将为 ${subscription.appName} · ${subscription.instanceName} 续费一个月，'
          '金额 ¥${subscription.monthlyPrice}。',
      confirmLabel: '确认支付',
    );
    if (!confirmed || !mounted) return;
    widget.consoleStore.renewSubscription(subscription.id);
    showAccountToast(context, '${subscription.appName} 续费成功');
  }

  Future<void> _cancelSubscription(
    BusinessSubscriptionRecord subscription,
  ) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '申请退订',
      message: '退订申请会提交至平台商业运营审核，当前周期到期前仍可正常使用。',
      confirmLabel: '提交申请',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    widget.consoleStore.requestCancellation(subscription.id);
    showAccountToast(context, '退订申请已提交');
  }

  void _handleAppAction(
    BuildContext context,
    ConsoleAppEntry app,
    String action,
  ) {
    switch (action) {
      case '应用设置':
        _editApp(context, app);
        return;
      case '访问权限':
        _showAppPermissions(context, app);
        return;
      case '查看详情':
        _showAppDetails(context, app);
        return;
      default:
        showAccountToast(context, '${app.title} · $action');
        return;
    }
  }

  Future<void> _editProject(BuildContext context, ProjectEntry project) async {
    var name = project.title;
    var description = project.notice.message;
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('项目设置 · ${project.id}'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('project-settings-name'),
                initialValue: name,
                decoration: const InputDecoration(
                  labelText: '* 项目名称',
                  hintText: '例如：AmieMall',
                ),
                onChanged: (value) => name = value,
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextFormField(
                key: const ValueKey('project-settings-description'),
                initialValue: description,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '项目说明',
                  hintText: '用于我的订阅展示的项目说明',
                ),
                onChanged: (value) => description = value,
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextFormField(
                initialValue: project.workspace,
                enabled: false,
                decoration: const InputDecoration(labelText: '工作区'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: '保存设置',
            onPressed: () {
              final nextName = name.trim();
              final nextDescription = description.trim();
              if (nextName.isEmpty) {
                showAccountToast(dialogContext, '项目名称不能为空');
                return;
              }
              Navigator.of(dialogContext).pop((nextName, nextDescription));
            },
          ),
        ],
      ),
    );
    if (result == null || !mounted || !context.mounted) return;
    widget.consoleStore.updateProjectSettings(
      project.id,
      name: result.$1,
      description: result.$2.isEmpty ? project.notice.message : result.$2,
    );
    showAccountToast(context, '项目设置已保存');
  }

  void _showProjectMembers(BuildContext context, ProjectEntry project) {
    final selected = Set<String>.of(
      widget.consoleStore.projectMembers[project.id] ??
          const {'李明', '陈晓', '王强'},
    );
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          const members = [
            ('李明', 'liming@example.com', '所有者'),
            ('陈晓', 'chenxiao@example.com', '管理员'),
            ('王强', 'wangqiang@example.com', '项目管理员'),
            ('赵敏', 'zhaomin@example.com', '普通成员'),
          ];
          return AlertDialog(
            title: Text('团队成员 · ${project.title}'),
            content: SizedBox(
              width: 500,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '勾选可以访问当前项目的团队成员。修改后会同步到项目权限。',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: accountMuted(context)),
                  ),
                  const SizedBox(height: RuQiSpacing.sm),
                  for (final member in members)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      secondary: AccountAvatar(label: member.$1, size: 30),
                      title: Text(member.$1),
                      subtitle: Text('${member.$2} · ${member.$3}'),
                      value: selected.contains(member.$1),
                      onChanged: member.$3 == '所有者'
                          ? null
                          : (checked) {
                              setDialogState(() {
                                if (checked == true) {
                                  selected.add(member.$1);
                                } else {
                                  selected.remove(member.$1);
                                }
                              });
                            },
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('取消'),
              ),
              AccountPrimaryButton(
                label: '保存成员',
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  widget.consoleStore.updateProjectMembers(
                    project.id,
                    selected,
                  );
                  showAccountToast(
                    context,
                    '${project.title} 已更新 ${selected.length} 名项目成员',
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editApp(BuildContext context, ConsoleAppEntry app) async {
    var name = app.title;
    var description = app.notice.message;
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('应用设置 · ${app.id}'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('business-app-settings-name'),
                initialValue: name,
                decoration: const InputDecoration(labelText: '* 应用名称'),
                onChanged: (value) => name = value,
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextFormField(
                key: const ValueKey('business-app-settings-description'),
                initialValue: description,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '应用说明',
                  hintText: '说明该应用提供的业务能力',
                ),
                onChanged: (value) => description = value,
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextFormField(
                initialValue: app.status.label,
                enabled: false,
                decoration: const InputDecoration(labelText: '当前状态'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: '保存设置',
            onPressed: () {
              final nextName = name.trim();
              if (nextName.isEmpty) {
                showAccountToast(dialogContext, '应用名称不能为空');
                return;
              }
              Navigator.of(dialogContext).pop((nextName, description.trim()));
            },
          ),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    widget.consoleStore.updateAppSettings(
      app.id,
      name: result.$1,
      description: result.$2,
    );
    showAccountToast(context, '${result.$1} 应用设置已保存');
  }

  void _showAppPermissions(BuildContext context, ConsoleAppEntry app) {
    final permissions = Set<String>.of(
      widget.consoleStore.appPermissions[app.id] ??
          const {'应用查看', '成员管理', '数据导出', '集成配置'},
    );
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('访问权限 · ${app.title}'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '控制当前团队在该应用中可使用的功能模块。',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
                const SizedBox(height: RuQiSpacing.md),
                for (final permission in const ['应用查看', '成员管理', '数据导出', '集成配置'])
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(permission),
                    value: permissions.contains(permission),
                    onChanged: (checked) {
                      setDialogState(() {
                        if (checked == true) {
                          permissions.add(permission);
                        } else {
                          permissions.remove(permission);
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            AccountPrimaryButton(
              label: '保存权限',
              onPressed: () {
                Navigator.of(dialogContext).pop();
                widget.consoleStore.updateAppPermissions(app.id, permissions);
                showAccountToast(
                  context,
                  '${app.title} 已保存 ${permissions.length} 项访问权限',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAppDetails(BuildContext context, ConsoleAppEntry app) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(app.title),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountInfoRow(
                icon: Icons.fingerprint_rounded,
                title: app.id,
                description: '应用唯一标识',
              ),
              AccountInfoRow(
                icon: Icons.domain_outlined,
                title: app.tag,
                description: app.subtitle,
              ),
              AccountInfoRow(
                icon: Icons.verified_user_outlined,
                title: app.status.label,
                description: '当前角色：${app.role}',
              ),
              const SizedBox(height: RuQiSpacing.sm),
              Text(
                app.notice.message,
                style: Theme.of(dialogContext).textTheme.bodySmall
                    ?.copyWith(color: accountMuted(dialogContext), height: 1.5),
              ),
            ],
          ),
        ),
        actions: [
          AccountPrimaryButton(
            label: '知道了',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }
}
