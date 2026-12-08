// 创建项目表单。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../models/new_project_value.dart';

class CreateProjectDialog extends StatefulWidget {
  const CreateProjectDialog({super.key});

  @override
  State<CreateProjectDialog> createState() => CreateProjectDialogState();
}

class CreateProjectDialogState extends State<CreateProjectDialog> {
  final _nameController = TextEditingController();
  final _workspaceController = TextEditingController(text: 'AmieMall');
  String _edition = 'B2C · 免费版';

  @override
  void dispose() {
    _nameController.dispose();
    _workspaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('创建项目'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('create-project-name'),
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '项目名称',
                hintText: '例如：TospinoMall · 加纳',
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TextField(
              controller: _workspaceController,
              decoration: const InputDecoration(labelText: '所属组织'),
            ),
            const SizedBox(height: RuQiSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _edition,
              decoration: const InputDecoration(labelText: '项目版本'),
              items: const [
                DropdownMenuItem(value: 'B2C · 免费版', child: Text('B2C · 免费版')),
                DropdownMenuItem(value: 'B2B · 专业版', child: Text('B2B · 专业版')),
                DropdownMenuItem(value: 'B2E · 企业版', child: Text('B2E · 企业版')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _edition = value);
              },
            ),
            const SizedBox(height: RuQiSpacing.sm),
            Text(
              '创建后由平台管理员完成项目授权。',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: accountMuted(context)),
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
          label: '创建项目',
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              showAccountToast(context, '请输入项目名称');
              return;
            }
            Navigator.of(context).pop(
              NewProjectValue(
                name: name,
                workspace: _workspaceController.text.trim().isEmpty
                    ? 'AmieMall'
                    : _workspaceController.text.trim(),
                edition: _edition,
              ),
            );
          },
        ),
      ],
    );
  }
}
