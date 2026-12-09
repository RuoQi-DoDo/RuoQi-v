// 邀请团队成员表单。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../models/team_models.dart';

class InviteMemberDialog extends StatefulWidget {
  const InviteMemberDialog({super.key});

  @override
  State<InviteMemberDialog> createState() => InviteMemberDialogState();
}

class InviteMemberDialogState extends State<InviteMemberDialog> {
  final _email = TextEditingController();
  String _role = '普通成员';

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('邀请成员'),
      content: SizedBox(
        width: 470,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RuQiTextField(
              key: const ValueKey('invite-member-email'),
              controller: _email,
              autofocus: true,
              label: '邮箱',
              hintText: 'member@example.com',
            ),
            const SizedBox(height: RuQiSpacing.md),
            RuQiSelectField<String>(
              value: _role,
              label: '团队角色',
              options: const [
                RuQiSelectOption(value: '管理员', label: '管理员'),
                RuQiSelectOption(value: '项目管理员', label: '项目管理员'),
                RuQiSelectOption(value: '普通成员', label: '普通成员'),
                RuQiSelectOption(value: '访客', label: '访客'),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _role = value);
              },
            ),
            const SizedBox(height: RuQiSpacing.md),
            const AccountInfoRow(
              icon: Icons.mark_email_unread_outlined,
              title: '发送邀请链接',
              description: '成员接受邀请后自动加入团队，并继承所选角色。',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        AccountPrimaryButton(
          label: '发送邀请',
          onPressed: () {
            final email = _email.text.trim();
            if (!email.contains('@')) {
              showAccountToast(context, '请输入有效邮箱');
              return;
            }
            Navigator.of(context)
                .pop(InviteMemberValue(email: email, role: _role));
          },
        ),
      ],
    );
  }
}
