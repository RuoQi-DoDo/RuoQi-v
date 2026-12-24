// 控制台：团队可接入的应用市场。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';
import '../workspace_store.dart';
import 'models/market_app.dart';
import 'widgets/application_onboarding_view.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key, required this.consoleStore});

  final BusinessConsoleStore consoleStore;

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  MarketApp? _applyingApp;

  @override
  Widget build(BuildContext context) {
    if (_applyingApp case final app?) {
      return ApplicationOnboardingView(
        app: app,
        qualifications: widget.consoleStore.qualifications,
        onExit: _closeOnboarding,
        onSubmitted: _completeOnboarding,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '应用市场',
            description: '发现并订阅当前团队可使用的业务应用和第三方服务。',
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
                                        ?.copyWith(fontWeight: FontWeight.w600),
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
                            const SizedBox(height: RuQiSpacing.lg),
                            Align(
                              alignment: Alignment.centerRight,
                              child: app.authorized
                                  ? AccountOutlineButton(
                                      label: '申请订阅',
                                      onPressed: () => _startOnboarding(app),
                                    )
                                  : AccountPrimaryButton(
                                      label: '申请订阅',
                                      onPressed: () => _startOnboarding(app),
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
    );
  }

  void _startOnboarding(MarketApp app) {
    setState(() => _applyingApp = app);
  }

  void _closeOnboarding() {
    setState(() => _applyingApp = null);
  }

  void _completeOnboarding(BusinessApplicationDraft draft) {
    widget.consoleStore.submitApplication(draft);
    setState(() => _applyingApp = null);
    showAccountToast(context, '${draft.appName} 订阅申请已提交');
  }
}
