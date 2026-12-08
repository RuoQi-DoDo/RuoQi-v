// 资质管理：个人与企业主体认证。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';
import 'widgets/qualification_panel.dart';

class QualificationPage extends StatelessWidget {
  const QualificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '资质管理',
            description: '统一查看与管理个人、企业主体资质和审核状态。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          QualificationPanel(
            onEdit: () async {
              final confirmed = await showAccountConfirmDialog(
                context,
                title: '提交企业资质',
                message: '系统将校验营业执照信息并提交人工审核，预计 1 个工作日内完成。',
                confirmLabel: '提交审核',
              );
              if (confirmed && context.mounted) {
                showAccountToast(context, '企业资质已提交审核');
              }
            },
          ),
        ],
      ),
    );
  }
}
