import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/shared/status_badge.dart';
import 'package:ruoqi_platform_pc/system/shared/table_card.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

import 'domain_models.dart';
import 'domain_notice.dart';
import 'portal_edit_panel.dart';

/// 系统管理-应用域：所有应用域下的门户与客户端入口。
class PortalListBody extends StatefulWidget {
  const PortalListBody({super.key, required this.store});

  final DomainCatalogStore store;

  @override
  State<PortalListBody> createState() => _PortalListBodyState();
}

class _PortalListBodyState extends State<PortalListBody> {
  String _query = '';
  String? _domainCode;

  List<ApplicationPortalDefinition> _filtered(
    List<ApplicationPortalDefinition> portals,
  ) {
    final query = _query.trim().toLowerCase();
    return [
      for (final portal in portals)
        if ((_domainCode == null || portal.domainCode == _domainCode) &&
            (query.isEmpty ||
                portal.name.toLowerCase().contains(query) ||
                portal.code.toLowerCase().contains(query) ||
                portal.description.toLowerCase().contains(query) ||
                (widget.store
                        .domainByCode(portal.domainCode)
                        ?.title
                        .toLowerCase()
                        .contains(query) ??
                    false)))
          portal,
    ];
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _createPortal() async {
    final created = await showPortalEditPanel(
      context,
      domains: widget.store.domains,
      initialDomainCode: _domainCode,
    );
    if (created == null || !mounted) return;
    if (widget.store.containsPortalCode(created.domainCode, created.code)) {
      _showMessage('该应用域下已存在门户编码 ${created.code}');
      return;
    }
    widget.store.addPortal(created);
    _showMessage('已新增门户 ${created.name}');
  }

  Future<void> _editPortal(ApplicationPortalDefinition portal) async {
    final updated = await showPortalEditPanel(
      context,
      domains: widget.store.domains,
      portal: portal,
    );
    if (updated == null || !mounted) return;
    widget.store.replacePortal(updated);
    _showMessage('${updated.name} 已保存');
  }

  void _togglePortal(ApplicationPortalDefinition portal) {
    if (portal.isBuiltIn) {
      _showMessage('${portal.name} 是系统基础门户，不能停用');
      return;
    }
    final enabled = !portal.enabled;
    widget.store.replacePortal(portal.copyWith(enabled: enabled));
    _showMessage('${portal.name} 已${enabled ? '启用' : '停用'}');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final portals = _filtered(widget.store.portals);
        final enabledCount = widget.store.portals
            .where((portal) => portal.enabled)
            .length;
        return ListView(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          children: [
            UserPageHeader(
              title: '门户与端',
              description: '管理应用域下的门户入口、访问边界和客户端类型。',
              actionLabel: '新增门户 / 端',
              onAction: _createPortal,
            ),
            const SizedBox(height: RuQiSpacing.md),
            const DomainNotice(
              message:
                  '门户代表独立的账号、权限或入驻边界；Web、PDA、H5 等客户端类型'
                  '用于区分运行时入口。若多个端共用同一套账号和角色，应记录在同一个'
                  '门户下，而不是重复创建门户。租户域下的“租户工作台”和“商业运营”'
                  '分别对应租户侧与平台侧入口。门户不发布到应用市场，市场商品来自'
                  '已发布的应用域。',
            ),
            const SizedBox(height: RuQiSpacing.md),
            _PortalFilterBar(
              query: _query,
              domainCode: _domainCode,
              domains: widget.store.domains,
              enabledCount: enabledCount,
              totalCount: widget.store.portals.length,
              onQueryChanged: (value) => setState(() => _query = value),
              onDomainChanged: (value) => setState(() => _domainCode = value),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TableCard(
              columns: const [
                (label: '门户 / 端', flex: 24),
                (label: '所属应用域', flex: 15),
                (label: '门户编码', flex: 14),
                (label: '访问边界', flex: 10),
                (label: '客户端', flex: 9),
                (label: '状态', flex: 8),
                (label: '操作', flex: 8),
              ],
              rowCount: portals.length,
              emptyText: '没有符合条件的门户或端',
              rowBuilder: (context, index) {
                final portal = portals[index];
                final domain = widget.store.domainByCode(portal.domainCode);
                return [
                  _PortalIdentity(portal: portal),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        domain?.title ?? portal.domainCode,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        domain?.systemName ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  CellText(portal.code, muted: true),
                  CellText(portal.accessBoundary.label),
                  StatusBadge(
                    label: portal.clientType.label,
                    tone: portal.clientType == PortalClientType.pda
                        ? StatusTone.info
                        : StatusTone.neutral,
                  ),
                  StatusBadge(
                    label: portal.isBuiltIn
                        ? '基础常驻'
                        : portal.enabled
                        ? '启用中'
                        : '已停用',
                    tone: portal.isBuiltIn || portal.enabled
                        ? StatusTone.success
                        : StatusTone.neutral,
                  ),
                  RuQiRowActionsMenu(
                    key: ValueKey(
                      'portal-actions-${portal.domainCode}-${portal.code}',
                    ),
                    actions: [
                      RuQiRowAction('编辑', () => _editPortal(portal)),
                      if (!portal.isBuiltIn)
                        RuQiRowAction(
                          portal.enabled ? '停用' : '启用',
                          () => _togglePortal(portal),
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

class _PortalFilterBar extends StatelessWidget {
  const _PortalFilterBar({
    required this.query,
    required this.domainCode,
    required this.domains,
    required this.enabledCount,
    required this.totalCount,
    required this.onQueryChanged,
    required this.onDomainChanged,
  });

  final String query;
  final String? domainCode;
  final List<ApplicationDomainDefinition> domains;
  final int enabledCount;
  final int totalCount;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String?> onDomainChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 2,
          child: RuQiSearchField(
            hintText: '搜索门户名称、编码、应用域或说明',
            onChanged: onQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.md),
        Expanded(
          flex: 4,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: RuQiSpacing.xs,
            runSpacing: RuQiSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('全部域'),
                selected: domainCode == null,
                onSelected: (_) => onDomainChanged(null),
              ),
              for (final domain in domains)
                ChoiceChip(
                  label: Text(domain.title),
                  selected: domainCode == domain.code,
                  onSelected: (_) => onDomainChanged(domain.code),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: RuQiSpacing.xs,
                  vertical: 6,
                ),
                child: Text(
                  '$enabledCount / $totalCount 启用',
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

class _PortalIdentity extends StatelessWidget {
  const _PortalIdentity({required this.portal});

  final ApplicationPortalDefinition portal;

  IconData get _icon => switch (portal.clientType) {
    PortalClientType.pda => Icons.qr_code_scanner_rounded,
    PortalClientType.h5 ||
    PortalClientType.miniProgram => Icons.phone_iphone_rounded,
    PortalClientType.app => Icons.apps_rounded,
    PortalClientType.web => Icons.language_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _icon,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: RuQiSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                portal.name,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                portal.description,
                maxLines: 1,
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
