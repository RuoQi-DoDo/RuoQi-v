import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/shared/status_badge.dart';
import 'package:ruoqi_platform_pc/system/shared/table_card.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

import 'domain_edit_panel.dart';
import 'domain_models.dart';
import 'domain_notice.dart';

/// 系统管理-应用域：所有应用域及归属门户的总览。
class DomainListBody extends StatefulWidget {
  const DomainListBody({super.key, required this.store, this.onOpenPortals});

  final DomainCatalogStore store;
  final VoidCallback? onOpenPortals;

  @override
  State<DomainListBody> createState() => _DomainListBodyState();
}

class _DomainListBodyState extends State<DomainListBody> {
  String _query = '';
  ApplicationDomainCategory? _category;

  List<ApplicationDomainDefinition> _filtered(
    List<ApplicationDomainDefinition> domains,
  ) {
    final query = _query.trim().toLowerCase();
    return [
      for (final domain in domains)
        if ((_category == null || domain.category == _category) &&
            (query.isEmpty ||
                domain.title.toLowerCase().contains(query) ||
                domain.systemName.toLowerCase().contains(query) ||
                domain.code.toLowerCase().contains(query) ||
                domain.description.toLowerCase().contains(query)))
          domain,
    ];
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _createDomain() async {
    final created = await showDomainEditPanel(context);
    if (created == null || !mounted) return;
    if (widget.store.containsDomainCode(created.code)) {
      _showMessage('域编码 ${created.code} 已存在');
      return;
    }
    widget.store.addDomain(created);
    _showMessage('已登记应用域 ${created.title}');
  }

  Future<void> _editDomain(ApplicationDomainDefinition domain) async {
    final updated = await showDomainEditPanel(context, domain: domain);
    if (updated == null || !mounted) return;
    widget.store.replaceDomain(updated);
    _showMessage('${updated.title} 已保存');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.store,
        TenantApplicationMarketStore.shared,
      ]),
      builder: (context, _) {
        final domains = _filtered(widget.store.domains);
        final businessCount = widget.store.domains
            .where(
              (domain) => domain.category == ApplicationDomainCategory.business,
            )
            .length;
        final portalCount = widget.store.portals.length;
        return ListView(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          children: [
            UserPageHeader(
              title: '应用域',
              description: '管理平台中所有应用域、系统边界及其归属门户。',
              actionLabel: '登记应用域',
              onAction: _createDomain,
            ),
            const SizedBox(height: RuQiSpacing.md),
            DomainNotice(
              message:
                  '应用域代表业务系统边界，例如仓储域就是 WMS；管理后台、货主后台和'
                  ' PDA 都归属于仓储域。租户域同时归组 business-pc 租户工作台与平台侧'
                  '商业运营。业务端应用市场发布的是应用域，不是门户；新增可运行系统'
                  '仍需接入服务、路由、菜单与权限。',
            ),
            const SizedBox(height: RuQiSpacing.md),
            _DomainFilterBar(
              query: _query,
              category: _category,
              domainCount: widget.store.domains.length,
              businessCount: businessCount,
              portalCount: portalCount,
              onQueryChanged: (value) => setState(() => _query = value),
              onCategoryChanged: (value) {
                setState(() => _category = value);
              },
            ),
            const SizedBox(height: RuQiSpacing.md),
            TableCard(
              columns: const [
                (label: '应用域', flex: 21),
                (label: '域编码', flex: 9),
                (label: '类型', flex: 9),
                (label: '门户 / 端', flex: 22),
                (label: '应用市场', flex: 14),
                (label: '订阅与访问', flex: 14),
                (label: '状态', flex: 7),
                (label: '操作', flex: 7),
              ],
              rowCount: domains.length,
              emptyText: '没有符合条件的应用域',
              rowBuilder: (context, index) {
                final domain = domains[index];
                return [
                  _DomainIdentity(domain: domain),
                  CellText(domain.code, muted: true),
                  StatusBadge(
                    label: domain.category.label,
                    tone: domain.category == ApplicationDomainCategory.business
                        ? StatusTone.info
                        : StatusTone.neutral,
                  ),
                  _PortalSummary(
                    portals: widget.store.portalsForDomain(domain.code),
                  ),
                  _MarketPublishSummary(domain: domain),
                  Wrap(
                    spacing: RuQiSpacing.xxs,
                    runSpacing: RuQiSpacing.xxs,
                    children: [
                      StatusBadge(
                        label: domain.subscriptionEnabled ? '可订阅' : '不可订阅',
                        tone: domain.subscriptionEnabled
                            ? StatusTone.success
                            : StatusTone.neutral,
                      ),
                      if (domain.platformOnly)
                        const StatusBadge(label: '仅平台访问', tone: StatusTone.info)
                      else
                        StatusBadge(
                          label: domain.accessEnabled ? '可访问' : '不可访问',
                          tone: domain.accessEnabled
                              ? StatusTone.success
                              : StatusTone.neutral,
                        ),
                    ],
                  ),
                  StatusBadge(
                    label: domain.isBuiltIn ? '基础常驻' : domain.lifecycle.label,
                    tone: domain.isBuiltIn
                        ? StatusTone.info
                        : domain.lifecycle == ApplicationDomainLifecycle.active
                        ? StatusTone.success
                        : StatusTone.warning,
                  ),
                  RuQiRowActionsMenu(
                    key: ValueKey('domain-actions-${domain.code}'),
                    actions: [
                      if (widget.onOpenPortals != null)
                        RuQiRowAction('查看门户 / 端', widget.onOpenPortals!),
                      RuQiRowAction(
                        domain.isBuiltIn ? '编辑展示信息' : '编辑域',
                        () => _editDomain(domain),
                      ),
                    ],
                  ),
                ];
              },
            ),
          ],
        );
      },
    );
  }
}

class _MarketPublishSummary extends StatelessWidget {
  const _MarketPublishSummary({required this.domain});

  final ApplicationDomainDefinition domain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!domain.canPublishToMarket) {
      return const StatusBadge(label: '不可发布', tone: StatusTone.neutral);
    }
    final listing = tenantApplicationPolicyForDomain(domain.code);
    if (listing == null || !listing.published) {
      return const StatusBadge(label: '未发布', tone: StatusTone.warning);
    }
    return Wrap(
      spacing: RuQiSpacing.xxs,
      runSpacing: RuQiSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const StatusBadge(label: '已发布', tone: StatusTone.success),
        Text(
          listing.name,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _DomainFilterBar extends StatelessWidget {
  const _DomainFilterBar({
    required this.query,
    required this.category,
    required this.domainCount,
    required this.businessCount,
    required this.portalCount,
    required this.onQueryChanged,
    required this.onCategoryChanged,
  });

  final String query;
  final ApplicationDomainCategory? category;
  final int domainCount;
  final int businessCount;
  final int portalCount;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<ApplicationDomainCategory?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 2,
          child: RuQiSearchField(
            hintText: '搜索域名称、系统、编码或说明',
            onChanged: onQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.md),
        Expanded(
          flex: 3,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: RuQiSpacing.xs,
            runSpacing: RuQiSpacing.xs,
            children: [
              ChoiceChip(
                label: Text('全部 $domainCount'),
                selected: category == null,
                onSelected: (_) => onCategoryChanged(null),
              ),
              ChoiceChip(
                label: Text('业务域 $businessCount'),
                selected: category == ApplicationDomainCategory.business,
                onSelected: (_) =>
                    onCategoryChanged(ApplicationDomainCategory.business),
              ),
              ChoiceChip(
                label: const Text('平台内部域'),
                selected:
                    category == ApplicationDomainCategory.platformInternal,
                onSelected: (_) => onCategoryChanged(
                  ApplicationDomainCategory.platformInternal,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: RuQiSpacing.xs,
                  vertical: 6,
                ),
                child: Text(
                  '$portalCount 个门户 / 端',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DomainIdentity extends StatelessWidget {
  const _DomainIdentity({required this.domain});

  final ApplicationDomainDefinition domain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(domain.icon, size: 18, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: RuQiSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                domain.title,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                domain.systemName,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PortalSummary extends StatelessWidget {
  const _PortalSummary({required this.portals});

  final List<ApplicationPortalDefinition> portals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (portals.isEmpty) {
      return Text(
        '尚未配置',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    final visible = portals.take(3).toList();
    final remaining = portals.length - visible.length;
    return Wrap(
      spacing: RuQiSpacing.xxs,
      runSpacing: RuQiSpacing.xxs,
      children: [
        for (final portal in visible)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              portal.name,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (remaining > 0)
          Text(
            '+$remaining',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
