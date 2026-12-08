// 新建团队表单。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../models/team_models.dart';

class CreateTeamDialog extends StatefulWidget {
  const CreateTeamDialog({super.key});

  @override
  State<CreateTeamDialog> createState() => CreateTeamDialogState();
}

class CreateTeamDialogState extends State<CreateTeamDialog> {
  final _name = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('新建团队'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('create-team-name'),
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '团队名称',
                hintText: '例如：加纳运营团队',
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TextField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '团队简介',
                hintText: '说明团队负责的业务范围',
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            const AccountInfoRow(
              icon: Icons.security_outlined,
              title: '创建者默认为团队所有者',
              description: '你可以继续邀请成员，并为不同成员分配角色。',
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
          label: '创建团队',
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) {
              showAccountToast(context, '请输入团队名称');
              return;
            }
            Navigator.of(context).pop(NewTeamValue(name: name));
          },
        ),
      ],
    );
  }
}
