import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:common/common.dart';

import 'system/system_settings_dialog.dart';
import 'appearance.dart';
import 'bootstrap/data_source.dart';
import 'console/account_pages.dart';
import 'console/catalog/widgets/platform_console_entry_card.dart';
import 'console/review/review_store.dart';
import 'console/shell/application_groups.dart';
import 'console/shell/platform_sidebar.dart';
import 'console/team/list/team_list_page.dart';
import 'tenant/operations_console_dialog.dart';
import 'tenant/operations_store.dart';
import 'wms/wms_console_dialog.dart';

/// 平台端（PC）首页：控制台入口。
///
/// 版式参考清爽型工作区：低饱和页头 + 单一入口面板 + 轻提示 + 页脚说明。
/// 颜色一律取自 DESIGN-consensus.md 的语义角色（ColorScheme / RuQiThemeExtension），
/// 不写死十六进制色值。
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.initialSection = PlatformConsoleSection.workbench,
    this.onSectionSelected,
    this.onConsoleSelected,
    this.themeMode = ThemeMode.light,
    this.onThemeModeChanged,
    this.accent = defaultAccentColor,
    this.onAccentChanged,
    this.reviewStore,
    this.operationsStore,
  });

  final PlatformConsoleSection initialSection;
  final ValueChanged<PlatformConsoleSection>? onSectionSelected;
  final ValueChanged<PlatformConsoleDestination>? onConsoleSelected;

  /// 当前背景模式（跟随系统 / 亮色 / 暗色），决定顶栏切换的选中项。
  final ThemeMode themeMode;

  /// 切换背景模式；为 null 时选项不可点（预览 / 测试场景）。
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  /// 当前强调色，由控制台主题页修改。
  final Color accent;

  /// 切换强调色；为 null 时主题页仅在页内预览。
  final ValueChanged<Color>? onAccentChanged;

  final PlatformReviewStore? reviewStore;
  final OperationsStore? operationsStore;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late PlatformConsoleSection _section;
  PlatformReviewStore? _fallbackReviewStore;
  OperationsStore? _fallbackOperationsStore;

  PlatformReviewStore get _reviewStore {
    return widget.reviewStore ??
        (_fallbackReviewStore ??= PlatformReviewStore());
  }

  OperationsStore get _operationsStore {
    return widget.operationsStore ??
        (_fallbackOperationsStore ??= OperationsStore());
  }

  @override
  void dispose() {
    _fallbackReviewStore?.dispose();
    _fallbackOperationsStore?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSection != widget.initialSection) {
      _section = widget.initialSection;
    }
  }

  void _selectSection(PlatformConsoleSection section) {
    final onSectionSelected = widget.onSectionSelected;
    if (onSectionSelected != null) {
      onSectionSelected(section);
      return;
    }
    setState(() => _section = section);
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = widget.themeMode;
    final onThemeModeChanged = widget.onThemeModeChanged;
    final accent = widget.accent;
    final onAccentChanged = widget.onAccentChanged;
    final colorScheme = Theme.of(context).colorScheme;
    // 文案可选中由 main.dart 的全站 builder 统一提供（ruoQiSelectionBuilder）。
    // 账号菜单里的快捷键角标 L 对应退出动作。
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyL): () =>
            confirmPlatformExit(context),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            // 规范 §6.7 顶部导航无阴影；用 1px 细线把顶栏与画布分开
            // （与入口页 `.doc-topbar` 的 border-bottom、ConsoleTopBar 一致）。
            shape: Border(
              bottom: BorderSide(color: colorScheme.outlineVariant),
            ),
            title: _TopBar(
              themeMode: themeMode,
              onThemeModeChanged: onThemeModeChanged,
            ),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PlatformSidebar(selected: _section, onSelected: _selectSection),
              Expanded(
                child: _buildContent(
                  context,
                  themeMode: themeMode,
                  onThemeModeChanged: onThemeModeChanged,
                  accent: accent,
                  onAccentChanged: onAccentChanged,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required ThemeMode themeMode,
    required ValueChanged<ThemeMode>? onThemeModeChanged,
    required Color accent,
    required ValueChanged<Color>? onAccentChanged,
  }) {
    final content = switch (_section) {
      PlatformConsoleSection.workbench => ListView(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
        children: [
          const _PageHeader(),
          const SizedBox(height: RuQiSpacing.lg),
          _WorkspacePanel(
            onOpen: (entry) {
              final onConsoleSelected = widget.onConsoleSelected;
              if (onConsoleSelected != null) {
                onConsoleSelected(entry.console);
                return;
              }
              _openPlatformConsole(
                context,
                entry.console,
                themeMode: themeMode,
                onThemeModeChanged: onThemeModeChanged,
                reviewStore: _reviewStore,
                operationsStore: _operationsStore,
              );
            },
          ),
          const SizedBox(height: RuQiSpacing.md),
          const _WorkspaceHint(),
          const SizedBox(height: RuQiSpacing.xl),
          const _PageFooter(),
        ],
      ),
      PlatformConsoleSection.tasks => const TasksPage(),
      PlatformConsoleSection.activity => const ActivityPage(),
      PlatformConsoleSection.team => const TeamListPage(),
      PlatformConsoleSection.localization => const LocalizationPage(),
      PlatformConsoleSection.keys => const KeysPage(),
      PlatformConsoleSection.mfa => const MfaPage(),
      PlatformConsoleSection.security => const SecurityPage(),
      PlatformConsoleSection.theme => ThemePage(
        themeMode: themeMode,
        accent: accent,
        onThemeModeChanged: onThemeModeChanged,
        onAccentChanged: onAccentChanged,
      ),
      PlatformConsoleSection.profile => const ProfilePage(),
    };
    // 工作台与主题配置不依赖业务 API，API 模式下也应保持可用。
    if (_section == PlatformConsoleSection.workbench ||
        _section == PlatformConsoleSection.theme) {
      return content;
    }
    return RuoQiDataSourceGate(
      domainId: PlatformDataDomain.console.id,
      child: content,
    );
  }
}

/// 账号菜单「退出」：二次确认后给出退出反馈（原型暂无登录页）。
Future<void> confirmPlatformExit(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('退出登录'),
      content: const Text('退出后需要重新登录才能回到平台工作台。'),
      actions: [
        TextButton(
          style: RuQiButtonStyles.tertiary(dialogContext),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          style: RuQiButtonStyles.primary(dialogContext),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('退出'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text('已退出登录（原型）')));
}

/// 左侧是品牌文案，右侧是背景模式切换 + 账号菜单。
class _TopBar extends StatelessWidget {
  const _TopBar({required this.themeMode, this.onThemeModeChanged});

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showDataSourceSwitcher =
        RuoQiDataSourceScope.maybeOf(context)?.showSwitcher ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.lg),
      child: Row(
        children: [
          const RuQiBrandMark(size: 24),
          const SizedBox(width: RuQiSpacing.xs),
          Text(
            'RuoQi-Platform',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          if (showDataSourceSwitcher) ...[
            const RuoQiDataSourceDevButton(),
            const SizedBox(width: RuQiSpacing.sm),
          ],
          RuQiThemeModeSwitch(
            themeMode: themeMode,
            onChanged: onThemeModeChanged,
          ),
          const SizedBox(width: RuQiSpacing.sm),
          UserMenuButton(
            name: 'Jengro',
            email: 'avey777@outlook.com',
            onExit: () => confirmPlatformExit(context),
          ),
        ],
      ),
    );
  }
}

/// 首页的三个控制台入口。
const _entries = <_ConsoleEntry>[
  _ConsoleEntry(
    icon: Icons.admin_panel_settings_outlined,
    title: '系统管理',
    subtitle: '系统全局管理',
    modules: '设置 · 用户 · 权限 · 菜单 · 应用域 · 基础 · 渠道 · 语言 · 日志',
    tag: '平台域',
    console: PlatformConsoleDestination.system,
  ),
  _ConsoleEntry(
    icon: Icons.dashboard_customize_outlined,
    title: '商业运营',
    subtitle: '客户、订阅与准入管理',
    modules: '客户 · 订阅与计费 · 团队空间 · 协作 · 客户应用 · 资质管理 · API 授权',
    tag: '租户域',
    console: PlatformConsoleDestination.operations,
  ),
  _ConsoleEntry(
    icon: Icons.warehouse_outlined,
    title: 'WMS管理',
    subtitle: '仓库管理后台',
    modules: '规则设置 · 出库作业 · 入库作业 · 仓内作业',
    tag: '仓储域',
    console: PlatformConsoleDestination.wms,
  ),
];

Future<void> _openPlatformConsole(
  BuildContext context,
  PlatformConsoleDestination selected, {
  ThemeMode? themeMode,
  ValueChanged<ThemeMode>? onThemeModeChanged,
  PlatformReviewStore? reviewStore,
  OperationsStore? operationsStore,
}) {
  final labels = [
    for (final app in PlatformConsoleDestination.values) app.label,
  ];
  void onAppSelected(int index) {
    _switchPlatformConsole(
      context,
      PlatformConsoleDestination.values[index],
      themeMode: themeMode,
      onThemeModeChanged: onThemeModeChanged,
      reviewStore: reviewStore,
    );
  }

  return switch (selected) {
    PlatformConsoleDestination.system => SystemSettingsDialog.show(
      context,
      appLabels: labels,
      selectedAppIndex: selected.index,
      onAppSelected: onAppSelected,
    ),
    PlatformConsoleDestination.operations => OperationsConsoleDialog.show(
      context,
      appLabels: labels,
      selectedAppIndex: selected.index,
      onAppSelected: onAppSelected,
      reviewStore: reviewStore,
      operationsStore: operationsStore,
    ),
    PlatformConsoleDestination.wms => WmsConsoleDialog.show(
      context,
      appLabels: labels,
      selectedAppIndex: selected.index,
      onAppSelected: onAppSelected,
    ),
  };
}

void _switchPlatformConsole(
  BuildContext context,
  PlatformConsoleDestination selected, {
  ThemeMode? themeMode,
  ValueChanged<ThemeMode>? onThemeModeChanged,
  PlatformReviewStore? reviewStore,
  OperationsStore? operationsStore,
}) {
  Navigator.of(context).pop();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted) {
      unawaited(
        _openPlatformConsole(
          context,
          selected,
          themeMode: themeMode,
          onThemeModeChanged: onThemeModeChanged,
          reviewStore: reviewStore,
          operationsStore: operationsStore,
        ),
      );
    }
  });
}

class _ConsoleEntry {
  const _ConsoleEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.modules,
    required this.tag,
    required this.console,
  });

  final IconData icon;
  final String title;

  /// 一句话定位，如「系统全局管理」。
  final String subtitle;

  /// 体系内的模块清单，用 `·` 分隔。
  final String modules;
  final String tag;

  final PlatformConsoleDestination console;
}

class _PageHeader extends StatelessWidget {
  const _PageHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final muted =
        theme.extension<RuQiThemeExtension>()?.inkMuted ??
        colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '平台工作台',
          // 页标题取 headlineLarge（28 / 600）；中文按 §2.4 复位负字距。
          style: zh(
            theme.textTheme.headlineLarge!.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: RuQiSpacing.xs),
        Text(
          '管理平台业务域与后台入口，进入控制台后可继续切换应用。',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: muted,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _WorkspaceHint extends StatelessWidget {
  const _WorkspaceHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.md,
        vertical: RuQiSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: colorScheme.primary,
          ),
          const SizedBox(width: RuQiSpacing.xs),
          Expanded(
            child: Text(
              '控制台会以全屏面板打开，关闭后返回当前工作台。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageFooter extends StatelessWidget {
  const _PageFooter();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted =
        theme.extension<RuQiThemeExtension>()?.inkMuted ??
        theme.colorScheme.onSurfaceVariant;
    return Text(
      'platform-pc · 平台端 PC 原型 · 端口 51000',
      style: theme.textTheme.bodySmall?.copyWith(color: muted),
    );
  }
}

class _WorkspacePanel extends StatelessWidget {
  const _WorkspacePanel({required this.onOpen});

  final ValueChanged<_ConsoleEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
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
            for (final entry in _entries)
              SizedBox(
                width: cardWidth,
                child: PlatformConsoleEntryCard(
                  icon: entry.icon,
                  title: entry.title,
                  subtitle: entry.subtitle,
                  modules: entry.modules,
                  tag: entry.tag,
                  onOpen: () => onOpen(entry),
                ),
              ),
          ],
        );
      },
    );
  }
}
