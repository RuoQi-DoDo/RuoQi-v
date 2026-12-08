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
            TextField(
              key: const ValueKey('invite-member-email'),
              controller: _email,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '邮箱',
                hintText: 'member@example.com',
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: '团队角色'),
              items: const [
                DropdownMenuItem(value: '管理员', child: Text('管理员')),
                DropdownMenuItem(value: '项目管理员', child: Text('项目管理员')),
                DropdownMenuItem(value: '普通成员', child: Text('普通成员')),
                DropdownMenuItem(value: '访客', child: Text('访客')),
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
