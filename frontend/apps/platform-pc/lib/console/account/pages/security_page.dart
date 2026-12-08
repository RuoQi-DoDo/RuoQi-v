// 工作区：账号登录方式与安全记录。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '账号安全',
            description: '管理登录密码、绑定方式和最近登录记录。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AccountInfoRow(
                  icon: Icons.lock_outline_rounded,
                  title: '登录密码',
                  description: '最近修改于 2025-02-18',
                  status: const AccountStatusDot(label: '已设置', filled: true),
                  trailing: TextButton(
                    onPressed: () => _passwordDialog(
                      context,
                      title: '修改密码',
                      includeOldPassword: true,
                    ),
                    child: const Text('修改密码'),
                  ),
                ),
                const Divider(height: 1),
                AccountInfoRow(
                  icon: Icons.smartphone_rounded,
                  title: '手机号',
                  description: '150****9521',
                  status: const AccountStatusDot(label: '已绑定', filled: true),
                  trailing: TextButton(
                    onPressed: () => _verifyDialog(context, '手机号'),
                    child: const Text('更换'),
                  ),
                ),
                const Divider(height: 1),
                AccountInfoRow(
                  icon: Icons.mail_outline_rounded,
                  title: '邮箱',
                  description: 'li***@example.com',
                  status: const AccountStatusDot(label: '已绑定', filled: true),
                  trailing: TextButton(
                    onPressed: () => _verifyDialog(context, '邮箱'),
                    child: const Text('更换'),
                  ),
                ),
                const Divider(height: 1),
                AccountInfoRow(
                  icon: Icons.security_outlined,
                  title: '多因素认证',
                  description: '已绑定手机号验证',
                  status: const AccountStatusDot(label: '已开启', filled: true),
                  onTap: () => showAccountToast(context, '已打开多因素认证'),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountSectionTitle(
                  title: '最近登录',
                  description: '如发现陌生设备，请立即修改密码。',
                  trailing: AccountOutlineButton(
                    label: '设置密码',
                    onPressed: () => _passwordDialog(
                      context,
                      title: '设置密码',
                      includeOldPassword: false,
                    ),
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                const AccountInfoRow(
                  icon: Icons.computer_rounded,
                  title: 'macOS · Chrome 134',
                  description: '上海 · 2025-03-04 09:12',
                  status: AccountStatusDot(label: '当前设备', filled: true),
                ),
                const AccountInfoRow(
                  icon: Icons.phone_iphone_rounded,
                  title: 'iOS · RuoQi App',
                  description: '深圳 · 2025-03-03 20:41',
                  status: AccountStatusDot(
                    label: '已信任',
                    color: accountGreen,
                    filled: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _passwordDialog(
    BuildContext context, {
    required String title,
    required bool includeOldPassword,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 470,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (includeOldPassword) ...[
                const TextField(
                  obscureText: true,
                  decoration: InputDecoration(labelText: '当前密码'),
                ),
                const SizedBox(height: RuQiSpacing.md),
              ],
              const TextField(
                obscureText: true,
                decoration: InputDecoration(labelText: '新密码'),
              ),
              const SizedBox(height: RuQiSpacing.md),
              const TextField(
                obscureText: true,
                decoration: InputDecoration(labelText: '确认新密码'),
              ),
              const SizedBox(height: RuQiSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '至少 8 位，包含字母和数字。',
                  style: Theme.of(dialogContext).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(dialogContext)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: '保存',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              showAccountToast(context, '密码已更新');
            },
          ),
        ],
      ),
    );
  }

  void _verifyDialog(BuildContext context, String target) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('更换$target'),
        content: SizedBox(
          width: 470,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(decoration: InputDecoration(labelText: '新$target')),
              const SizedBox(height: RuQiSpacing.md),
              Row(
                children: [
                  const Expanded(
                    child: TextField(
                      decoration: InputDecoration(labelText: '验证码'),
                    ),
                  ),
                  const SizedBox(width: RuQiSpacing.sm),
                  SizedBox(
                    height: 48,
                    child: AccountOutlineButton(
                      label: '获取验证码',
                      onPressed: () => showAccountToast(context, '验证码已发送'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: '确认更换',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              showAccountToast(context, '$target 已更换');
            },
          ),
        ],
      ),
    );
  }
}
