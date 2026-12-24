// 工作台：申请记录子视图。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

/// 直接占用控制台右侧内容区，左侧导航保持可见。
class ApplicationRecordsView extends StatelessWidget {
  const ApplicationRecordsView({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(
            RuQiSpacing.sm,
            RuQiSpacing.sm,
            RuQiSpacing.lg,
            RuQiSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('application-records-back'),
                tooltip: '返回工作台',
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
              ),
              const SizedBox(width: RuQiSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '申请记录',
                      style: zh(
                        theme.textTheme.titleLarge!.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '查看已提交的项目与应用申请审核进度。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: accountMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
            child: const AccountPanel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  AccountInfoRow(
                    icon: Icons.hourglass_top_rounded,
                    title: 'B2B · 专业版',
                    description: '店铺授权申请 · 2025-03-04 09:26',
                    status: AccountStatusDot(
                      label: '等待审核',
                      color: accountOrange,
                      filled: true,
                    ),
                  ),
                  Divider(height: 1),
                  AccountInfoRow(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'B2C · 免费版',
                    description: '已通过审核 · 2025-02-28 16:11',
                    status: AccountStatusDot(label: '已通过', filled: true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
