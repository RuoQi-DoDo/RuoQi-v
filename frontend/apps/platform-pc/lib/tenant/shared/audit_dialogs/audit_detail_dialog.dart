// 审核详情（对应 查看）。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';

class AuditDetailDialog extends StatelessWidget {
  const AuditDetailDialog({
    super.key,
    this.title = '审核详情',
    this.subtitle = '查看本次提交的审核信息与处理记录。',
    this.status,
    this.remark,
  });

  final String title;
  final String subtitle;
  final String? status;
  final String? remark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 700,
      height: 600,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$title\n',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: accountMuted(context)),
            ),
            const SizedBox(height: RuQiSpacing.lg),
            AccountPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReviewDetailRow(
                    label: '审核结果：',
                    value: status ?? '待审核',
                    valueColor: status == '审核通过'
                        ? accountGreen
                        : status == '审核未通过'
                        ? accountRed
                        : accountOrange,
                  ),
                  ReviewDetailRow(
                    label: '审核时间：',
                    value: status == null ? '尚未审核' : '2026-03-18 16:30',
                  ),
                  ReviewDetailRow(
                    label: '原因/说明：',
                    value: remark?.isNotEmpty == true ? remark! : '暂无额外说明',
                  ),
                  const ReviewDetailRow(
                    label: '内部备注：',
                    value: '记录仅对商业运营人员可见',
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
