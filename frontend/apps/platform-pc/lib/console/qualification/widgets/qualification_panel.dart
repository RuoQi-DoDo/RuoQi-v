// 资质信息面板，由资质档案页和团队工作区共用。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class QualificationPanel extends StatefulWidget {
  const QualificationPanel({super.key, required this.onEdit});

  final VoidCallback onEdit;

  @override
  State<QualificationPanel> createState() => QualificationPanelState();
}

class QualificationPanelState extends State<QualificationPanel> {
  int _type = 0;

  @override
  Widget build(BuildContext context) {
    final personal = _type == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: RuQiSpacing.xs,
          children: [
            ChoiceChip(
              label: const Text('个人资质'),
              selected: personal,
              onSelected: (_) => setState(() => _type = 0),
            ),
            ChoiceChip(
              label: const Text('企业资质'),
              selected: !personal,
              onSelected: (_) => setState(() => _type = 1),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountSectionTitle(
                title: personal ? '个人实名认证' : '企业主体认证',
                description: personal ? '用于店铺开通和团队权限校验。' : '认证通过后可申请跨境站点和企业应用。',
                trailing: AccountStatusDot(
                  label: personal ? '已认证' : '待审核',
                  color: personal ? accountGreen : accountOrange,
                  filled: true,
                ),
              ),
              const SizedBox(height: RuQiSpacing.lg),
              _DetailPair(
                leftLabel: personal ? '姓名' : '企业名称',
                leftValue: personal ? '李明' : '深圳XX有限责任公司',
                rightLabel: personal ? '证件号码' : '统一信用代码',
                rightValue: personal
                    ? '4403**********291X'
                    : '91440300********8N',
              ),
              const SizedBox(height: RuQiSpacing.md),
              _DetailPair(
                leftLabel: personal ? '认证手机号' : '法定代表人',
                leftValue: '150****9521',
                rightLabel: personal ? '认证时间' : '注册地址',
                rightValue: personal ? '2025-02-18' : '深圳市南山区',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Align(
                alignment: Alignment.centerRight,
                child: AccountOutlineButton(
                  label: personal ? '查看材料' : '补充资料',
                  onPressed: widget.onEdit,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailPair extends StatelessWidget {
  const _DetailPair({
    required this.leftLabel,
    required this.leftValue,
    required this.rightLabel,
    required this.rightValue,
  });

  final String leftLabel;
  final String leftValue;
  final String rightLabel;
  final String rightValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Detail(label: leftLabel, value: leftValue),
        ),
        const SizedBox(width: RuQiSpacing.lg),
        Expanded(
          child: _Detail(label: rightLabel, value: rightValue),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: accountMuted(context),
          ),
        ),
        const SizedBox(height: 5),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
