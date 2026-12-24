import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../account_widgets.dart';
import '../models/market_app.dart';

/// 用户授权型应用的订阅确认视图。
///
/// 商城等应用只需要租户确认授权范围，不会进入平台订阅准入审核队列。
class ApplicationAuthorizationView extends StatefulWidget {
  const ApplicationAuthorizationView({
    super.key,
    required this.app,
    required this.onExit,
    required this.onAuthorized,
  });

  final MarketApp app;
  final VoidCallback onExit;
  final VoidCallback onAuthorized;

  @override
  State<ApplicationAuthorizationView> createState() =>
      _ApplicationAuthorizationViewState();
}

class _ApplicationAuthorizationViewState
    extends State<ApplicationAuthorizationView> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 32, 18),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('market-authorization-back'),
                  tooltip: '返回应用市场',
                  onPressed: widget.onExit,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Expanded(
                  child: Text(
                    '授权订阅 ${widget.app.name}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 8, 32, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AccountPanel(
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: widget.app.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            widget.app.icon,
                            color: widget.app.color,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: RuQiSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.app.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.app.description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: accountMuted(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        AccountStatusDot(
                          label: '用户授权',
                          color: accountGreen,
                          filled: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  AccountPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AccountSectionTitle(
                          title: '授权范围',
                          description: '确认后立即可用，无需提交企业资料或等待平台准入审核。',
                        ),
                        const SizedBox(height: RuQiSpacing.md),
                        const Divider(height: 1),
                        for (final scope in widget.app.authorizationScopes) ...[
                          AccountInfoRow(
                            icon: Icons.check_circle_outline_rounded,
                            title: scope,
                            description: '授权给 ${widget.app.name} 用于当前租户业务处理',
                          ),
                          const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  AccountPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AccountSectionTitle(
                          title: '授权主体',
                          description: '授权只作用于当前租户，不会扩展到其他租户或成员。',
                        ),
                        const SizedBox(height: RuQiSpacing.sm),
                        const AccountInfoRow(
                          icon: Icons.domain_outlined,
                          title: defaultBusinessTenantName,
                          description: '当前租户',
                        ),
                        Material(
                          type: MaterialType.transparency,
                          child: CheckboxListTile(
                            key: const ValueKey('market-authorization-consent'),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text('我已知晓并同意向 ${widget.app.name} 授权上述范围'),
                            value: _agreed,
                            onChanged: (value) {
                              setState(() => _agreed = value == true);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 12, 32, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: widget.onExit,
                  child: const Text('取消'),
                ),
                const SizedBox(width: RuQiSpacing.sm),
                FilledButton(
                  key: const ValueKey('market-authorization-confirm'),
                  onPressed: () {
                    if (!_agreed) {
                      showAccountToast(context, '请先确认授权范围');
                      return;
                    }
                    widget.onAuthorized();
                  },
                  child: const Text('确认授权'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
