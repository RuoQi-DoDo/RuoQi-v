// 工作区：个人档案与联系方式。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _name = TextEditingController(text: '李明');
  final _nickname = TextEditingController(text: 'Account:main');
  final _email = TextEditingController(text: 'li***@example.com');
  final _phone = TextEditingController(text: '150****9521');

  @override
  void dispose() {
    _name.dispose();
    _nickname.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '个人档案',
            description: '维护个人基本资料、联系方式与账号身份信息。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            child: Row(
              children: [
                const AccountAvatar(label: '李', size: 64),
                const SizedBox(width: RuQiSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '李明',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Account:main · 主账号',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: accountMuted(context)),
                      ),
                    ],
                  ),
                ),
                AccountOutlineButton(
                  label: '更换头像',
                  onPressed: () => showAccountToast(context, '请选择新的头像文件'),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AccountSectionTitle(
                  title: '基本信息',
                  description: '这些信息会展示给团队成员。',
                ),
                const SizedBox(height: RuQiSpacing.lg),
                _ProfileField(
                  label: '姓名',
                  child: TextField(controller: _name),
                ),
                const SizedBox(height: RuQiSpacing.md),
                _ProfileField(
                  label: '账号名称',
                  child: TextField(controller: _nickname),
                ),
                const SizedBox(height: RuQiSpacing.md),
                _ProfileField(
                  label: '邮箱',
                  child: TextField(controller: _email),
                ),
                const SizedBox(height: RuQiSpacing.md),
                _ProfileField(
                  label: '手机号',
                  child: TextField(controller: _phone),
                ),
                const SizedBox(height: RuQiSpacing.md),
                _ProfileField(
                  label: '所属组织',
                  child: const TextField(
                    controller: null,
                    decoration: InputDecoration(hintText: '深圳XX有限责任公司'),
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                Align(
                  alignment: Alignment.centerRight,
                  child: AccountPrimaryButton(
                    label: '保存修改',
                    onPressed: () => showAccountToast(context, '个人档案已保存'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          const AccountPanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AccountInfoRow(
                  icon: Icons.badge_outlined,
                  title: '账号标识',
                  description: 'Account:main · ID 10086241',
                ),
                Divider(height: 1),
                AccountInfoRow(
                  icon: Icons.verified_user_outlined,
                  title: '身份认证',
                  description: '个人实名认证已通过',
                  status: AccountStatusDot(label: '已认证', filled: true),
                ),
                Divider(height: 1),
                AccountInfoRow(
                  icon: Icons.business_outlined,
                  title: '企业身份',
                  description: '深圳XX有限责任公司 · 管理员',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: child,
          ),
        ),
      ],
    );
  }
}
