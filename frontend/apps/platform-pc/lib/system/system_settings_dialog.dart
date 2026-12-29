import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../bootstrap/data_source.dart';

import 'package:ruoqi_platform_pc/system/channels_module/ai_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/ecommerce_platform_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/email_settings_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/erp_crm_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/exchange_rate_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/geocoding_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/identity_auth_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/logistics_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/ocr_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/settings_module/encoding_rules_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/external_channels_page/index.dart';
import 'package:ruoqi_platform_pc/system/settings_module/general_settings_page/index.dart';
import 'package:ruoqi_platform_pc/system/settings_module/localization_settings_page/index.dart';
import 'package:ruoqi_platform_pc/system/settings_module/login_registration_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/ott_messages_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/payment_settings_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/payout_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/push_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/permissions_module/permission_management_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/sms_settings_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/tax_compliance_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/timezone_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/translation_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/webhook_page/index.dart';
import 'package:ruoqi_platform_pc/system/settings_module/verification_messages_page/index.dart';
import 'package:ruoqi_platform_pc/system/users_module/roles_page/index.dart';
import 'package:ruoqi_platform_pc/system/users_module/user_management_page/index.dart';
import 'package:ruoqi_platform_pc/system/menus_module/menus_page/index.dart';
import 'package:ruoqi_platform_pc/system/basic_module/currency_page/index.dart';
import 'package:ruoqi_platform_pc/system/basic_module/rate_history_page/index.dart';
import 'package:ruoqi_platform_pc/system/basic_module/region_country_page/index.dart';
import 'package:ruoqi_platform_pc/system/basic_module/tz_database_page/index.dart';
import 'package:ruoqi_platform_pc/system/basic_module/utc_timezone_page/index.dart';
import 'package:ruoqi_platform_pc/system/basic_module/world_geo_page/index.dart';
import 'package:ruoqi_platform_pc/system/localization_module/export_translations_page/index.dart';
import 'package:ruoqi_platform_pc/system/localization_module/import_translations_page/index.dart';
import 'package:ruoqi_platform_pc/system/localization_module/languages_page/index.dart';
import 'package:ruoqi_platform_pc/system/localization_module/translations_page/index.dart';
import 'package:ruoqi_platform_pc/system/logs_module/login_logs_page/index.dart';
import 'package:ruoqi_platform_pc/system/logs_module/operation_logs_page/index.dart';
import 'package:ruoqi_platform_pc/system/logs_module/payment_logs_page/index.dart';
import 'package:ruoqi_platform_pc/system/logs_module/verification_logs_page/index.dart';
import 'package:ruoqi_platform_pc/console/shell/application_groups.dart';
import 'package:ruoqi_platform_pc/system/domains_module/domain_management_page/index.dart';
import 'package:ruoqi_platform_pc/system/domains_module/domain_management_page/domain_models.dart';
import 'package:ruoqi_platform_pc/system/domains_module/domain_management_page/portal_list_page.dart';
import 'package:ruoqi_platform_pc/system/domains_module/market_list_page/index.dart';

/// 系统管理（系统全局管理）入口弹窗。
///
/// 按 DESIGN-consensus.md 规范实现：
/// - 顶部导航栏：surface 背景 + onSurface 文本、高 56、无阴影（§6.7）；
/// - 左侧菜单：surface + `outlineVariant` 描边，选中项 `primaryContainer` + 主色；
/// - 右侧内容区：按比例展示对应原型页面（裁掉原型自身的顶栏与侧栏，避免重复）。
///
/// 后续接入真实业务页面时，只需扩展 [_businessBodies] 中对应的原型页面映射。
class SystemSettingsDialog {
  static Future<void> show(
    BuildContext context, {
    List<String> appLabels = const [],
    int selectedAppIndex = 0,
    ValueChanged<int>? onAppSelected,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) => _SystemSettingsDialog(
        appLabels: appLabels,
        selectedAppIndex: selectedAppIndex,
        onAppSelected: onAppSelected,
      ),
    );
  }
}

const _sectionSlugs = [
  'settings',
  'users',
  'permissions',
  'menus',
  'domains',
  'basic',
  'channels',
  'localization',
  'logs',
];

const systemSettingsDefaultPageRouteId = 'general';

const _channelRouteIds = {
  'email',
  'sms',
  'ott-messages',
  'payment',
  'identity-auth',
  'auth-login',
  'timezone-channel',
  'exchange-rate-channel',
  'push-channel',
  'payout-channel',
  'webhook',
  'sso-channel',
  'logistics-channel',
  'geocoding-channel',
  'tax-compliance-channel',
  'ecommerce-platform-channel',
  'erp-crm-channel',
  'translation-channel',
  'ocr-channel',
  'ai-channel',
  'external-channels',
};

const _channelRouteAliases = {
  'auth-login': 'identity-auth',
  'sso-channel': 'identity-auth',
};

typedef SystemSettingsSelectionChanged = void Function(
  String sectionSlug,
  String pageRouteId,
);

/// 将系统管理板块与页面路由统一规范化为可分享的静态地址。
String systemSettingsLocation(String sectionSlug, String pageRouteId) {
  final canonicalPageRouteId = _channelRouteAliases[pageRouteId] ?? pageRouteId;
  final normalizedSectionSlug =
      sectionSlug == 'settings' && _channelRouteIds.contains(pageRouteId)
      ? 'channels'
      : sectionSlug;
  final sectionIndex = _sectionSlugs.indexOf(normalizedSectionSlug);
  final safeSectionIndex = sectionIndex < 0 ? 0 : sectionIndex;
  final items = _sections[safeSectionIndex].items;
  final itemIndex = items.indexWhere(
    (item) => item.routeId == canonicalPageRouteId,
  );
  final safeItemIndex = itemIndex < 0 ? 0 : itemIndex;
  return '/platform/system/'
      '${_sectionSlugs[safeSectionIndex]}/${items[safeItemIndex].routeId}';
}

/// URL 路由模式下的系统管理控制台。
class SystemSettingsRoutePage extends StatelessWidget {
  const SystemSettingsRoutePage({
    super.key,
    required this.sectionSlug,
    required this.pageRouteId,
    required this.onSelectionChanged,
    required this.onExit,
    this.appLabels = const [],
    this.selectedAppIndex = 0,
    this.onAppSelected,
  });

  final String sectionSlug;
  final String pageRouteId;
  final SystemSettingsSelectionChanged onSelectionChanged;
  final VoidCallback onExit;
  final List<String> appLabels;
  final int selectedAppIndex;
  final ValueChanged<int>? onAppSelected;

  @override
  Widget build(BuildContext context) {
    final sectionIndex = _sectionSlugs.indexOf(sectionSlug);
    final safeSectionIndex = sectionIndex < 0 ? 0 : sectionIndex;
    final itemIndex = _sections[safeSectionIndex].items.indexWhere(
      (item) => item.routeId == pageRouteId,
    );
    return _SystemSettingsDialog(
      key: ValueKey('$safeSectionIndex-${itemIndex < 0 ? 0 : itemIndex}'),
      initialSectionIndex: safeSectionIndex,
      initialItemIndex: itemIndex < 0 ? 0 : itemIndex,
      onSelectionChanged: (nextSectionIndex, nextItemIndex) {
        onSelectionChanged(
          _sectionSlugs[nextSectionIndex],
          _sections[nextSectionIndex].items[nextItemIndex].routeId,
        );
      },
      appLabels: appLabels,
      selectedAppIndex: selectedAppIndex,
      onAppSelected: onAppSelected,
      onExit: onExit,
    );
  }
}

class _SidebarItem {
  const _SidebarItem(this.label, this.routeId, this.prototypeId);

  final String label;
  final String routeId;
  final String prototypeId;
}

class _SidebarSection {
  const _SidebarSection(this.label, this.items);

  final String label;
  final List<_SidebarItem> items;
}

/// 已优化为业务静态页的菜单项（原型页面 ID → 正文组件）。
/// 未收录的菜单项仍回退到原型预览。
final _businessBodies = <String, WidgetBuilder>{
  'ja7Hc6Rku': (_) => const VerificationMessagesBody(),
  '1_d9YGUlp': (_) => const SmsSettingsBody(),
  'Z0K3xYMgZ': (_) => const GeneralSettingsBody(),
  'EDryRTyjx': (_) => const LocalizationBody(),
  'j7jNSg7DW': (_) => const EmailSettingsBody(),
  'jOWxGolr4': (_) => const EncodingRulesBody(),
  'external-channels': (_) => const ExternalChannelsBody(),
  'timezone-channel': (_) => const TimezoneChannelBody(),
  'exchange-rate-channel': (_) => const ExchangeRateChannelBody(),
  'identity-auth': (_) => const IdentityAuthBody(),
  'push-channel': (_) => const PushChannelBody(),
  'payout-channel': (_) => const PayoutChannelBody(),
  'webhook': (_) => const WebhookBody(),
  'logistics-channel': (_) => const LogisticsChannelBody(),
  'geocoding-channel': (_) => const GeocodingChannelBody(),
  'tax-compliance-channel': (_) => const TaxComplianceChannelBody(),
  'ecommerce-platform-channel': (_) => const EcommercePlatformChannelBody(),
  'erp-crm-channel': (_) => const ErpCrmChannelBody(),
  'translation-channel': (_) => const TranslationChannelBody(),
  'ocr-channel': (_) => const OcrChannelBody(),
  'ai-channel': (_) => const AiChannelBody(),
  'ott-messages': (_) => const OttMessagesBody(),
  'payment-settings': (_) => const PaymentSettingsBody(),
  'StMQ4cWti': (_) => const UsersBody(),
  'c50tDa7pFz': (_) => const PermissionsBody(),
  'XdvqIaB7_': (_) => const MenusBody(),
  'xZC4jWHWG': (_) => const WorldGeoBody(),
  'X0RCGzKUh': (_) => const RegionCountryBody(),
  'OJxsBTfEu': (_) => const UtcBody(),
  'aDfXovdwxK': (_) => const TzDatabaseBody(),
  'kFob4v_V6': (_) => const CurrencyBody(),
  'zvYxL_RQg': (_) => const RateHistoryBody(),
  'u7tmb4OBc': (_) => const LanguagesBody(),
  'UXGGZPuR9': (_) => const TranslationsBody(),
  'TpHbkdGMq': (_) => const ImportTranslationsBody(),
  'yq9YeBSKX': (_) => const ExportTranslationsBody(),
  'JSCSQH1Kc': (_) => const VerificationLogsBody(),
  'WkvHvCC8i': (_) => const OperationLogsBody(),
  'BYfUtX8cV': (_) => const LoginLogsBody(),
  'DwOYjtX0r': (_) => const PaymentLogsBody(),
};

/// 九个板块及其左侧菜单项，顺序与 管理后台 原型顶部导航一致。
/// 每个菜单项的裁切起点与展示尺寸由原型页面实际内容边界计算得到，
/// 避免固定偏移把页面元素裁掉。
const _sections = [
  _SidebarSection('设置', [
    _SidebarItem('通用', 'general', 'Z0K3xYMgZ'),
    _SidebarItem('本地化', 'localization', 'EDryRTyjx'),
    _SidebarItem('编码规则', 'encoding-rules', 'jOWxGolr4'),
    _SidebarItem('验证消息', 'verification-messages', 'ja7Hc6Rku'),
    _SidebarItem('身份认证', 'login-registration', 'login-registration'),
  ]),
  _SidebarSection('用户', [
    _SidebarItem('用户', 'users', 'StMQ4cWti'),
    _SidebarItem('角色', 'roles', 'c11sjQSJ1'),
  ]),
  _SidebarSection('权限', [_SidebarItem('权限', 'permissions', 'c50tDa7pFz')]),
  _SidebarSection('菜单', [_SidebarItem('菜单', 'menus', 'XdvqIaB7_')]),
  _SidebarSection('应用域', [
    _SidebarItem('域列表', 'list', 'domain-list'),
    _SidebarItem('门户与端', 'portals', 'domain-portals'),
    _SidebarItem('应用市场', 'market', 'domain-market'),
  ]),
  _SidebarSection('基础', [
    _SidebarItem('世界地理规划', 'world-geo', 'xZC4jWHWG'),
    _SidebarItem('地区&国家', 'regions-countries', 'X0RCGzKUh'),
    _SidebarItem('UTC', 'utc', 'OJxsBTfEu'),
    _SidebarItem('时区数据库', 'timezone-database', 'aDfXovdwxK'),
    _SidebarItem('货币', 'currency', 'kFob4v_V6'),
    _SidebarItem('汇率', 'exchange-rate-history', 'zvYxL_RQg'),
  ]),
  _SidebarSection('渠道', [
    _SidebarItem('身份渠道', 'identity-auth', 'identity-auth'),
    _SidebarItem('电子邮件', 'email', 'j7jNSg7DW'),
    _SidebarItem('短信渠道', 'sms', '1_d9YGUlp'),
    _SidebarItem('OTT渠道', 'ott-messages', 'ott-messages'),
    _SidebarItem('支付渠道', 'payment', 'payment-settings'),
    _SidebarItem('付款渠道', 'payout-channel', 'payout-channel'),
    _SidebarItem('时区渠道', 'timezone-channel', 'timezone-channel'),
    _SidebarItem('汇率渠道', 'exchange-rate-channel', 'exchange-rate-channel'),
    _SidebarItem('税率合规渠道', 'tax-compliance-channel', 'tax-compliance-channel'),
    _SidebarItem('翻译渠道', 'translation-channel', 'translation-channel'),
    _SidebarItem('OCR渠道', 'ocr-channel', 'ocr-channel'),
    _SidebarItem('AI渠道', 'ai-channel', 'ai-channel'),
    _SidebarItem('推送渠道', 'push-channel', 'push-channel'),
    _SidebarItem('Webhook', 'webhook', 'webhook'),
    _SidebarItem('地理编码渠道', 'geocoding-channel', 'geocoding-channel'),
    _SidebarItem('物流渠道', 'logistics-channel', 'logistics-channel'),
    _SidebarItem(
      '电商平台集成渠道',
      'ecommerce-platform-channel',
      'ecommerce-platform-channel',
    ),
    _SidebarItem('ERP/CRM系统渠道', 'erp-crm-channel', 'erp-crm-channel'),
    _SidebarItem('其他渠道', 'external-channels', 'external-channels'),
  ]),
  _SidebarSection('语言', [
    _SidebarItem('多语言', 'languages', 'u7tmb4OBc'),
    _SidebarItem('翻译', 'translations', 'UXGGZPuR9'),
    _SidebarItem('导入', 'import-translations', 'TpHbkdGMq'),
    _SidebarItem('导出', 'export-translations', 'yq9YeBSKX'),
  ]),
  _SidebarSection('日志', [
    _SidebarItem('验证日志', 'verification-logs', 'JSCSQH1Kc'),
    _SidebarItem('操作日志', 'operation-logs', 'WkvHvCC8i'),
    _SidebarItem('登录日志', 'login-logs', 'BYfUtX8cV'),
    _SidebarItem('支付日志', 'payment-logs', 'DwOYjtX0r'),
  ]),
];

const systemConsoleRouteId = 'system';

/// 左侧菜单宽度，与 权限 页左侧面板一致。
const _leftMenuWidth = 300.0;

class _SystemSettingsDialog extends StatefulWidget {
  const _SystemSettingsDialog({
    super.key,
    this.initialSectionIndex = 0,
    this.initialItemIndex = 0,
    this.onSelectionChanged,
    this.onExit,
    this.appLabels = const [],
    this.selectedAppIndex = 0,
    this.onAppSelected,
  });

  final int initialSectionIndex;
  final int initialItemIndex;
  final void Function(int sectionIndex, int itemIndex)? onSelectionChanged;
  final VoidCallback? onExit;
  final List<String> appLabels;
  final int selectedAppIndex;
  final ValueChanged<int>? onAppSelected;

  @override
  State<_SystemSettingsDialog> createState() => _SystemSettingsDialogState();
}

class _SystemSettingsDialogState extends State<_SystemSettingsDialog> {
  late int _sectionIndex;
  late int _itemIndex;
  String _selectedMenuApplicationId = 'platform-system';
  final DomainCatalogStore _domainCatalog = DomainCatalogStore.seed();

  _SidebarSection get _section => _sections[_sectionIndex];

  @override
  void initState() {
    super.initState();
    _sectionIndex = widget.initialSectionIndex.clamp(0, _sections.length - 1);
    _itemIndex = widget.initialItemIndex.clamp(
      0,
      _sections[_sectionIndex].items.length - 1,
    );
  }

  @override
  void dispose() {
    _domainCatalog.dispose();
    super.dispose();
  }

  void _notifySelection() {
    widget.onSelectionChanged?.call(_sectionIndex, _itemIndex);
  }

  void _selectSection(int index) {
    setState(() {
      _sectionIndex = index;
      _itemIndex = 0;
    });
    _notifySelection();
  }

  void _selectItem(int index) {
    setState(() => _itemIndex = index);
    _notifySelection();
  }

  /// 角色页「设置权限」跳转到权限板块（选中 权限 子项）。
  void _openPermissions() {
    setState(() {
      _sectionIndex = _sections.indexWhere((section) => section.label == '权限');
      _itemIndex = 0;
    });
    _notifySelection();
  }

  /// 应用域页「查看门户 / 端」：切换到同板块的门户清单。
  void _openDomainPortals() {
    final sectionIndex = _sections.indexWhere(
      (section) => section.label == '应用域',
    );
    if (sectionIndex < 0) return;
    final itemIndex = _sections[sectionIndex].items.indexWhere(
      (item) => item.routeId == 'portals',
    );
    if (itemIndex < 0) return;
    setState(() {
      _sectionIndex = sectionIndex;
      _itemIndex = itemIndex;
    });
    _notifySelection();
  }

  void _openIdentityChannel() {
    final sectionIndex = _sections.indexWhere(
      (section) => section.label == '渠道',
    );
    final itemIndex = _sections[sectionIndex].items.indexWhere(
      (item) => item.routeId == 'identity-auth',
    );
    if (itemIndex < 0) return;
    setState(() {
      _sectionIndex = sectionIndex;
      _itemIndex = itemIndex;
    });
    _notifySelection();
  }

  Widget? _bodyFor(BuildContext context, _SidebarItem item) {
    if (item.prototypeId == 'domain-list') {
      return DomainListBody(
        store: _domainCatalog,
        onOpenPortals: _openDomainPortals,
      );
    }
    if (item.prototypeId == 'domain-portals') {
      return PortalListBody(store: _domainCatalog);
    }
    if (item.prototypeId == 'domain-market') {
      return const MarketListBody();
    }
    if (item.routeId == 'login-registration') {
      return LoginRegistrationBody(
        onOpenVerificationMessages: () {
          final index = _section.items.indexWhere(
            (candidate) => candidate.routeId == 'verification-messages',
          );
          if (index >= 0) {
            _selectItem(index);
          }
        },
        onOpenIdentityChannel: _openIdentityChannel,
      );
    }
    if (item.prototypeId == 'c11sjQSJ1') {
      return RolesBody(onOpenPermissions: _openPermissions);
    }
    if (item.prototypeId == 'XdvqIaB7_') {
      return MenusBody(applicationId: _selectedMenuApplicationId);
    }
    return _businessBodies[item.prototypeId]?.call(context);
  }

  @override
  Widget build(BuildContext context) {
    final item = _section.items[_itemIndex];
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: '管理后台',
            brandLabel: 'RuoQi-Platform',
            sectionIndex: _sectionIndex,
            onSectionSelected: _selectSection,
            onExit: widget.onExit ?? () => Navigator.of(context).pop(),
            tabs: [for (final s in _sections) s.label],
            appLabels: widget.appLabels,
            selectedAppIndex: widget.selectedAppIndex,
            onAppSelected: widget.onAppSelected,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_section.label == '菜单')
                  _ApplicationGroupMenu(
                    groups: platformApplicationGroups,
                    selectedApplicationId: _selectedMenuApplicationId,
                    onApplicationSelected: (applicationId) {
                      setState(() {
                        _selectedMenuApplicationId = applicationId;
                      });
                    },
                  )
                else if (_section.label != '权限')
                  _LeftMenu(
                    section: _section,
                    selectedIndex: _itemIndex,
                    onSelected: _selectItem,
                  ),
                Expanded(
                  child: RuoQiDataSourceGate(
                    domainId: PlatformDataDomain.system.id,
                    child: ConsoleContentTheme(
                      child: _PageContentView(
                        key: ValueKey(item.routeId),
                        body: _bodyFor(context, item),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 其他板块沿用右侧内容页对应的二级菜单。
class _LeftMenu extends StatefulWidget {
  const _LeftMenu({
    required this.section,
    required this.selectedIndex,
    required this.onSelected,
  });

  final _SidebarSection section;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<_LeftMenu> createState() => _LeftMenuState();
}

class _LeftMenuState extends State<_LeftMenu> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = widget.section.items
        .where((item) => item.label.contains(_query))
        .toList();
    return Container(
      width: _leftMenuWidth,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RuQiSpacing.lg,
              RuQiSpacing.md,
              RuQiSpacing.lg,
              RuQiSpacing.sm,
            ),
            child: RuQiSearchField(
              hintText: '搜索菜单',
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text('无匹配菜单', style: TextStyle(fontSize: 14)),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final originalIndex = widget.section.items.indexOf(item);
                      final selected = originalIndex == widget.selectedIndex;
                      return InkWell(
                        onTap: () => widget.onSelected(originalIndex),
                        onHover: (_) {},
                        child: Container(
                          height: 40,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 40),
                          color: selected
                              ? theme.colorScheme.primaryContainer
                              : Colors.transparent,
                          child: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(
                              horizontal: RuQiSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? theme.colorScheme.primaryContainer
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.label,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: selected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// 左侧应用组导航：只展示 platform / business 应用清单。
/// 选中应用后的菜单与页面统一在内容区展示。
class _ApplicationGroupMenu extends StatefulWidget {
  const _ApplicationGroupMenu({
    required this.groups,
    required this.selectedApplicationId,
    required this.onApplicationSelected,
  });

  final List<PlatformApplicationGroup> groups;
  final String selectedApplicationId;
  final ValueChanged<String> onApplicationSelected;

  @override
  State<_ApplicationGroupMenu> createState() => _ApplicationGroupMenuState();
}

class _ApplicationGroupMenuState extends State<_ApplicationGroupMenu> {
  String _query = '';

  bool _matches(String value) {
    return value.toLowerCase().contains(_query.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = <(PlatformApplicationGroup, List<PlatformApplicationEntry>)>[
      for (final group in widget.groups)
        (
          group,
          group.apps.where((app) {
            final groupMatches = _matches(group.label);
            final appMatches = _matches(app.label);
            return groupMatches || appMatches;
          }).toList(),
        ),
    ].where((entry) => entry.$2.isNotEmpty).toList();

    return Container(
      width: _leftMenuWidth,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RuQiSpacing.lg,
              RuQiSpacing.md,
              RuQiSpacing.lg,
              RuQiSpacing.sm,
            ),
            child: RuQiSearchField(
              hintText: '搜索应用',
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          Expanded(
            child: groups.isEmpty
                ? const Center(
                    child: Text('无匹配应用', style: TextStyle(fontSize: 14)),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(
                      vertical: RuQiSpacing.xs,
                    ),
                    children: [
                      for (final (group, apps) in groups) ...[
                        _buildGroupHeader(context, group),
                        for (final app in apps) _buildApp(context, app),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupHeader(
    BuildContext context,
    PlatformApplicationGroup group,
  ) {
    final theme = Theme.of(context);
    return Container(
      key: ValueKey('application-group-${group.label}'),
      padding: const EdgeInsets.fromLTRB(
        RuQiSpacing.md,
        RuQiSpacing.sm,
        RuQiSpacing.md,
        RuQiSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              group.label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '${group.apps.length}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApp(BuildContext context, PlatformApplicationEntry app) {
    final theme = Theme.of(context);
    final selected = app.id == widget.selectedApplicationId;
    return InkWell(
      key: ValueKey('application-app-${app.id}'),
      onTap: selected ? null : () => widget.onApplicationSelected(app.id),
      child: Container(
        constraints: const BoxConstraints(minHeight: 42),
        padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primaryContainer
              : Colors.transparent,
        ),
        child: Row(
          children: [
            const SizedBox(width: 22),
            Icon(
              app.icon,
              size: 17,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: RuQiSpacing.sm),
            Expanded(
              child: Text(
                app.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 内容区：展示业务页正文。
class _PageContentView extends StatelessWidget {
  const _PageContentView({super.key, this.body});

  /// 业务页正文；
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    if (body != null) {
      return ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: body,
      );
    }
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: const Center(child: Text('页面开发中')),
    );
  }
}
