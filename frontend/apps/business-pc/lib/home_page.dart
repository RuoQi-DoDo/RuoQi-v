import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'appearance.dart';
import 'bootstrap/data_source.dart';
import 'console/account_pages.dart';
import 'console/billing/billing_page.dart';
import 'console/catalog/data/console_catalog.dart';
import 'console/catalog/models/console_entry.dart';
import 'console/finance/balance_ledger_page.dart';
import 'console/finance/card_wallet_page.dart';
import 'console/finance/invoice_records_page.dart';
import 'console/finance/my_balance_page.dart';
import 'console/finance/recharge_page.dart';
import 'console/finance/recharge_bills_page.dart';
import 'console/finance/receipt_bills_page.dart';
import 'console/finance/receipt_apply_page.dart';
import 'console/market/market_page.dart';
import 'console/participation.dart';
import 'console/shell/business_top_bar.dart';
import 'console/subscription/subscription_page.dart';
import 'console/team/models/team_models.dart';
import 'console/team/team.dart';
import 'console/workspace_store.dart';

/// 业务端（PC）首页：我的订阅。
///
/// 客户 / 商户 / 伙伴业务域在弹窗内打开原型；账户控制台页面
/// 直接由左侧账号菜单切换，避免再套一层账户平台导航。
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.section = BusinessConsoleSection.participation,
    this.onSectionSelected,
    this.onOpenApp,
    this.onManageTeam,
    this.themeMode = ThemeMode.light,
    this.onThemeModeChanged,
    this.accent = defaultAccentColor,
    this.onAccentChanged,
    this.consoleStore,
    this.invoiceInitialTab = InvoiceCenterTab.records,
  });

  final BusinessConsoleSection section;
  final ValueChanged<BusinessConsoleSection>? onSectionSelected;
  final ValueChanged<ConsoleAppEntry>? onOpenApp;
  final ValueChanged<TeamItem>? onManageTeam;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final Color accent;
  final ValueChanged<Color>? onAccentChanged;
  final BusinessConsoleStore? consoleStore;
  final InvoiceCenterTab invoiceInitialTab;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late BusinessConsoleSection _section;
  BusinessConsoleStore? _fallbackStore;

  BusinessConsoleStore get _consoleStore {
    return widget.consoleStore ?? (_fallbackStore ??= BusinessConsoleStore());
  }

  @override
  void dispose() {
    _fallbackStore?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _section = widget.section;
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section != widget.section) {
      _section = widget.section;
    }
  }

  void _selectSection(BusinessConsoleSection section) {
    final onSectionSelected = widget.onSectionSelected;
    if (onSectionSelected != null) {
      onSectionSelected(section);
      return;
    }
    setState(() => _section = section);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        shape: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
        title: BusinessTopBar(
          themeMode: widget.themeMode,
          onThemeModeChanged: widget.onThemeModeChanged,
        ),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AccountSidebar(selected: _section, onSelected: _selectSection),
          Expanded(
            child: ConsoleContentTheme(
              child: _ConsoleContent(
                section: _section,
                themeMode: widget.themeMode,
                accent: widget.accent,
                onThemeModeChanged: widget.onThemeModeChanged,
                onAccentChanged: widget.onAccentChanged,
                onOpenApp: widget.onOpenApp,
                onManageTeam: widget.onManageTeam,
                onOpenBilling: () =>
                    _selectSection(BusinessConsoleSection.billing),
                onOpenMarket: () =>
                    _selectSection(BusinessConsoleSection.market),
                consoleStore: _consoleStore,
                invoiceInitialTab: widget.invoiceInitialTab,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 租户控制台菜单。与商业运营的菜单和状态边界以
/// `common` 中的 `tenantConsoleLinkages` 为唯一契约。
enum BusinessConsoleSection {
  participation('workbench', label: '工作台', icon: Icons.grid_view_rounded),
  subscription('subscription', label: '我的订阅', icon: Icons.layers_outlined),
  tasks('tasks', label: '任务', icon: Icons.assignment_outlined),
  activity('activity', label: '动态', icon: Icons.notifications_none_rounded),
  team('team', label: '团队', icon: Icons.groups_outlined),
  billing('billing', label: '订阅计费', icon: Icons.receipt_long_outlined),
  recharge('recharge', label: '支付申请', icon: Icons.add_card_outlined),
  rechargeBilling(
    'recharge-billing',
    label: '支付账单',
    icon: Icons.receipt_outlined,
  ),
  receiptBilling(
    'receipt-billing',
    label: '收款账单',
    icon: Icons.account_balance_wallet_outlined,
  ),
  myBalance('my-balance', label: '我的余额', icon: Icons.account_balance_outlined),
  balanceLedger(
    'balance-ledger',
    label: '余额流水',
    icon: Icons.receipt_long_outlined,
  ),
  cardWallet(
    'card-wallet',
    label: '卡包管理',
    icon: Icons.account_balance_wallet_outlined,
  ),
  receiptApply(
    'receipt-apply',
    label: '收款申请',
    icon: Icons.currency_exchange_rounded,
  ),
  invoiceRecords(
    'invoice-records',
    label: '开票记录',
    icon: Icons.description_outlined,
  ),
  localization('localization', label: '本土化', icon: Icons.language_rounded),
  keys('keys', label: '密钥', icon: Icons.vpn_key_outlined),
  mfa('mfa', label: '多因素', icon: Icons.security_outlined),
  security('security', label: '安全', icon: Icons.shield_outlined),
  qualification('qualification', label: '资质管理', icon: Icons.verified_outlined),
  theme('theme', label: '主题', icon: Icons.palette_outlined),
  profile('profile', label: '个人档案', icon: Icons.person_outline_rounded),
  market('market', label: '应用市场', icon: Icons.apps_outlined);

  const BusinessConsoleSection(
    this.routeId, {
    required this.label,
    required this.icon,
  });

  final String routeId;
  final String label;
  final IconData icon;
}

class _SidebarGroup {
  const _SidebarGroup(this.label, this.sections);

  final String label;
  final List<BusinessConsoleSection> sections;
}

const _sidebarGroups = [
  _SidebarGroup('业务', [
    BusinessConsoleSection.subscription,
    BusinessConsoleSection.billing,
    BusinessConsoleSection.qualification,
  ]),
  _SidebarGroup('我的钱包', [
    BusinessConsoleSection.myBalance,
    BusinessConsoleSection.balanceLedger,
  ]),
  _SidebarGroup('外部收支', [
    BusinessConsoleSection.recharge,
    BusinessConsoleSection.rechargeBilling,
    BusinessConsoleSection.receiptApply,
    BusinessConsoleSection.receiptBilling,
    BusinessConsoleSection.cardWallet,
  ]),
  _SidebarGroup('发票', [BusinessConsoleSection.invoiceRecords]),
  _SidebarGroup('协作', [
    BusinessConsoleSection.team,
    BusinessConsoleSection.tasks,
    BusinessConsoleSection.activity,
  ]),
  _SidebarGroup('账号', [
    BusinessConsoleSection.keys,
    BusinessConsoleSection.mfa,
    BusinessConsoleSection.security,
  ]),
  _SidebarGroup('个人', [
    BusinessConsoleSection.localization,
    BusinessConsoleSection.theme,
    BusinessConsoleSection.profile,
  ]),
  _SidebarGroup('发现', [BusinessConsoleSection.market]),
];

class _ConsoleContent extends StatelessWidget {
  const _ConsoleContent({
    required this.section,
    required this.themeMode,
    required this.accent,
    this.onThemeModeChanged,
    this.onAccentChanged,
    this.onOpenApp,
    this.onManageTeam,
    this.onOpenBilling,
    this.onOpenMarket,
    required this.consoleStore,
    required this.invoiceInitialTab,
  });

  final BusinessConsoleSection section;
  final ThemeMode themeMode;
  final Color accent;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final ValueChanged<Color>? onAccentChanged;
  final ValueChanged<ConsoleAppEntry>? onOpenApp;
  final ValueChanged<TeamItem>? onManageTeam;
  final VoidCallback? onOpenBilling;
  final VoidCallback? onOpenMarket;
  final BusinessConsoleStore consoleStore;
  final InvoiceCenterTab invoiceInitialTab;

  @override
  Widget build(BuildContext context) {
    final content = switch (section) {
      BusinessConsoleSection.participation => ParticipationPage(
        onOpenApp: onOpenApp,
        onOpenBilling: onOpenBilling,
        consoleStore: consoleStore,
      ),
      BusinessConsoleSection.tasks => const TasksPage(),
      BusinessConsoleSection.activity => const ActivityPage(),
      BusinessConsoleSection.team => TeamListPage(
        consoleStore: consoleStore,
        onManageTeam: onManageTeam,
      ),
      BusinessConsoleSection.subscription => SubscriptionPage(
        consoleStore: consoleStore,
        onOpenMarket: onOpenMarket,
      ),
      BusinessConsoleSection.billing => BillingPage(consoleStore: consoleStore),
      BusinessConsoleSection.recharge => PaymentApplyPage(
        billingStore: consoleStore.billingStore,
      ),
      BusinessConsoleSection.rechargeBilling => RechargeBillsPage(
        billingStore: consoleStore.billingStore,
      ),
      BusinessConsoleSection.receiptBilling => ReceiptBillsPage(
        billingStore: consoleStore.billingStore,
      ),
      BusinessConsoleSection.myBalance => MyBalancePage(
        billingStore: consoleStore.billingStore,
      ),
      BusinessConsoleSection.balanceLedger => BalanceLedgerPage(
        billingStore: consoleStore.billingStore,
      ),
      BusinessConsoleSection.cardWallet => CardWalletPage(
        store: consoleStore.cardWalletStore,
      ),
      BusinessConsoleSection.receiptApply => ReceiptApplyPage(
        billingStore: consoleStore.billingStore,
        consoleStore: consoleStore,
      ),
      BusinessConsoleSection.invoiceRecords => InvoiceRecordsPage(
        billingStore: consoleStore.billingStore,
        initialTab: invoiceInitialTab,
      ),
      BusinessConsoleSection.localization => const LocalizationPage(),
      BusinessConsoleSection.keys => KeysPage(
        credentialStore: consoleStore.credentialStore,
      ),
      BusinessConsoleSection.mfa => const MfaPage(),
      BusinessConsoleSection.security => const SecurityPage(),
      BusinessConsoleSection.market => MarketPage(consoleStore: consoleStore),
      BusinessConsoleSection.theme => ThemePage(
        themeMode: themeMode,
        accent: accent,
        onThemeModeChanged: onThemeModeChanged,
        onAccentChanged: onAccentChanged,
      ),
      BusinessConsoleSection.profile => const ProfilePage(),
      BusinessConsoleSection.qualification => QualificationPage(
        consoleStore: consoleStore,
      ),
    };
    // 主题配置只作用于本地外观，不依赖业务 API。
    if (section == BusinessConsoleSection.theme) return content;
    return RuoQiDataSourceGate(
      domainId: BusinessDataDomain.console.id,
      child: content,
    );
  }
}

/// 业务端控制台侧栏。
class _AccountSidebar extends StatelessWidget {
  const _AccountSidebar({required this.selected, required this.onSelected});

  final BusinessConsoleSection selected;
  final ValueChanged<BusinessConsoleSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final groupColor =
        theme.extension<RuQiThemeExtension>()?.inkMuted ??
        colorScheme.onSurfaceVariant;

    return Container(
      width: 208,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(right: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                key: const ValueKey('business-sidebar-scroll'),
                padding: const EdgeInsets.only(top: 4, bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SidebarItem(
                      key: ValueKey(
                        'business-nav-${BusinessConsoleSection.participation.name}',
                      ),
                      section: BusinessConsoleSection.participation,
                      selected:
                          selected == BusinessConsoleSection.participation,
                      count: businessConsoleApps.length,
                      onTap: () =>
                          onSelected(BusinessConsoleSection.participation),
                    ),
                    for (final (groupIndex, group)
                        in _sidebarGroups.indexed) ...[
                      Padding(
                        key: ValueKey('business-group-${group.label}'),
                        padding: EdgeInsets.fromLTRB(
                          20,
                          groupIndex == 0 ? 4 : 10,
                          16,
                          2,
                        ),
                        child: Text(
                          group.label,
                          style: zh(
                            theme.textTheme.labelSmall!.copyWith(
                              color: groupColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      for (final section in group.sections)
                        _SidebarItem(
                          key: ValueKey('business-nav-${section.name}'),
                          section: section,
                          selected: section == selected,
                          count: section == BusinessConsoleSection.participation
                              ? businessConsoleApps.length
                              : null,
                          onTap: () => onSelected(section),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({
    super.key,
    required this.section,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final BusinessConsoleSection section;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final background = widget.selected
        ? colorScheme.primaryContainer
        : Colors.transparent;
    final foreground = widget.selected
        ? colorScheme.onPrimaryContainer
        : _hovered
        ? theme.colorScheme.onSurface
        : colorScheme.onSurfaceVariant;

    return Semantics(
      selected: widget.selected,
      button: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: RuQiMotion.resolve(context, RuQiMotion.fast),
          curve: RuQiMotion.easeOut,
          margin: const EdgeInsets.symmetric(
            horizontal: RuQiSpacing.sm,
            vertical: 1,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: widget.onTap,
              hoverColor: Colors.transparent,
              focusColor: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: RuQiSpacing.sm,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.section.icon,
                      size: 18,
                      color: widget.selected ? colorScheme.primary : foreground,
                    ),
                    const SizedBox(width: RuQiSpacing.xs),
                    Expanded(
                      child: Text(
                        widget.section.label,
                        style: zh(
                          theme.textTheme.bodyMedium!.copyWith(
                            color: foreground,
                            fontWeight: widget.selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    if (widget.count case final count?)
                      Text(
                        '$count',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: foreground,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
