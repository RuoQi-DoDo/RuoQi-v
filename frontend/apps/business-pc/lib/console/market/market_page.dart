// 控制台：团队可接入的应用市场。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';
import '../workspace_store.dart';
import 'models/market_app.dart';
import 'widgets/application_authorization_view.dart';
import 'widgets/application_onboarding_view.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key, required this.consoleStore});

  final BusinessConsoleStore consoleStore;

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  MarketApp? _applyingApp;
  MarketApp? _authorizingApp;

  @override
  Widget build(BuildContext context) {
    if (_authorizingApp case final app?) {
      return ApplicationAuthorizationView(
        app: app,
        onExit: _closeViews,
        onAuthorized: () => _completeAuthorization(app),
      );
    }
    if (_applyingApp case final app?) {
      return ApplicationOnboardingView(
        app: app,
        qualifications: widget.consoleStore.qualifications,
        onExit: _closeViews,
        onSubmitted: _completeOnboarding,
      );
    }

    return ListenableBuilder(
      listenable: TenantApplicationMarketStore.shared,
      builder: (context, _) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AccountPageHeader(
              title: '应用市场',
              description: '发现并订阅平台已发布到市场的业务应用和第三方服务。',
            ),
            const SizedBox(height: RuQiSpacing.lg),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1040
                    ? 3
                    : constraints.maxWidth >= 680
                    ? 2
                    : 1;
                final width =
                    (constraints.maxWidth - RuQiSpacing.md * (columns - 1)) /
                    columns;
                return Wrap(
                  spacing: RuQiSpacing.md,
                  runSpacing: RuQiSpacing.md,
                  children: [
                    for (final app in marketApps)
                      SizedBox(
                        width: width,
                        child: AccountPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: app.color.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Icon(
                                      app.icon,
                                      color: app.color,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: RuQiSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      app.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  AccountStatusDot(
                                    label: app.status,
                                    color: app.authorized
                                        ? accountGreen
                                        : context.accountPrimary,
                                    filled: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: RuQiSpacing.md),
                              Text(
                                app.description,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: accountMuted(context),
                                      height: 1.5,
                                    ),
                              ),
                              const SizedBox(height: RuQiSpacing.sm),
                              Wrap(
                                spacing: RuQiSpacing.xs,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  AccountStatusDot(
                                    label: app.accessTypeLabel,
                                    color: app.usesUserAuthorization
                                        ? accountGreen
                                        : context.accountPrimary,
                                  ),
                                  Text(
                                    app.usesUserAuthorization
                                        ? '授权后立即可用'
                                        : '需平台准入审核',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: accountMuted(context),
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: RuQiSpacing.lg),
                              Align(
                                alignment: Alignment.centerRight,
                                child: app.authorized
                                    ? AccountOutlineButton(
                                        label: _actionLabel(app),
                                        onPressed: () => _startAccess(app),
                                      )
                                    : AccountPrimaryButton(
                                        label: _actionLabel(app),
                                        onPressed: () => _startAccess(app),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _startAccess(MarketApp app) {
    setState(() {
      if (app.usesUserAuthorization) {
        _authorizingApp = app;
        _applyingApp = null;
      } else {
        _applyingApp = app;
        _authorizingApp = null;
      }
    });
  }

  void _closeViews() {
    setState(() {
      _applyingApp = null;
      _authorizingApp = null;
    });
  }

  String _actionLabel(MarketApp app) {
    if (app.usesUserAuthorization) {
      return app.authorized ? '重新授权' : '立即授权';
    }
    return '申请订阅';
  }

  void _completeAuthorization(MarketApp app) {
    widget.consoleStore.authorizeApplication(
      BusinessAuthorizationDraft(
        appId: app.id,
        appName: app.name,
        scopes: app.authorizationScopes,
      ),
    );
    setState(() {
      _authorizingApp = null;
      _applyingApp = null;
    });
    showAccountToast(context, '${app.name} 授权已完成');
  }

  void _completeOnboarding(BusinessApplicationDraft draft) {
    widget.consoleStore.submitApplication(draft);
    setState(() => _applyingApp = null);
    showAccountToast(context, '${draft.appName} 订阅申请已提交');
  }
}
