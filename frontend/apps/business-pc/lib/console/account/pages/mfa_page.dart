// 工作区：多因素认证方式管理。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class MfaPage extends StatefulWidget {
  const MfaPage({super.key});

  @override
  State<MfaPage> createState() => _MfaPageState();
}

class _MfaPageState extends State<MfaPage> {
  final _bound = <String>{'手机号'};

  @override
  Widget build(BuildContext context) {
    final methods = [
      ('手机号', '接收短信验证码', Icons.smartphone_rounded, '150****9521'),
      ('身份验证器', '使用 6 位动态验证码', Icons.qr_code_2_rounded, '未绑定'),
      ('安全密钥', '使用 Passkey 或硬件安全密钥', Icons.key_rounded, '未绑定'),
      ('恢复码', '在其他验证方式不可用时使用', Icons.restore_rounded, '未生成'),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '多因素认证',
            description: '添加第二种验证方式，降低账号在密码泄露后的安全风险。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: context.accountPrimary.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.security_rounded,
                    color: context.accountPrimary,
                    size: 27,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '账号保护',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '已启用 ${_bound.length} 项验证方式，建议至少绑定两种。',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: accountMuted(context)),
                      ),
                    ],
                  ),
                ),
                AccountStatusDot(
                  label: '保护中',
                  color: accountGreen,
                  filled: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          AccountPanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (index, method) in methods.indexed) ...[
                  AccountInfoRow(
                    icon: method.$3,
                    title: method.$1,
                    description: '${method.$2} · ${method.$4}',
                    status: _bound.contains(method.$1)
                        ? const AccountStatusDot(label: '已绑定', filled: true)
                        : const AccountStatusDot(
                            label: '未绑定',
                            color: accountOrange,
                            filled: true,
                          ),
                    trailing: TextButton(
                      onPressed: () => _toggleMethod(context, method.$1),
                      child: Text(_bound.contains(method.$1) ? '取消绑定' : '绑定'),
                    ),
                  ),
                  if (index != methods.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleMethod(BuildContext context, String method) async {
    if (_bound.contains(method)) {
      final confirmed = await showAccountConfirmDialog(
        context,
        title: '取消绑定',
        message: '取消 $method 后将无法使用该方式完成二次验证。',
        confirmLabel: '取消绑定',
        danger: true,
      );
      if (confirmed && context.mounted) {
        setState(() => _bound.remove(method));
        showAccountToast(context, '$method 已取消绑定');
      }
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('绑定$method'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                method == '手机号'
                    ? Icons.smartphone_rounded
                    : Icons.qr_code_2_rounded,
                size: 84,
                color: context.accountPrimary,
              ),
              const SizedBox(height: RuQiSpacing.md),
              Text(
                method == '身份验证器'
                    ? '使用身份验证器扫描二维码，然后输入 6 位动态验证码。'
                    : '完成身份验证后即可启用 $method。',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: RuQiSpacing.md),
              const TextField(
                decoration: InputDecoration(
                  labelText: '验证码',
                  hintText: '请输入 6 位验证码',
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
            label: '完成绑定',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              setState(() => _bound.add(method));
              showAccountToast(context, '$method 已绑定');
            },
          ),
        ],
      ),
    );
  }
}
