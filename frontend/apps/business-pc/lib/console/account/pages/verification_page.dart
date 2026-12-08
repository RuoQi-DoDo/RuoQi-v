// 工作区：通用验证页面。
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  int _mode = 0;
  final _target = TextEditingController(text: '150****9521');
  final _code = TextEditingController();
  Timer? _timer;
  int _seconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _target.dispose();
    _code.dispose();
    super.dispose();
  }

  void _sendCode() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _seconds--;
        if (_seconds <= 0) timer.cancel();
      });
    });
    showAccountToast(context, _mode == 0 ? '验证码已发送至手机' : '验证码已发送至邮箱');
  }

  void _verify() {
    if (_code.text.trim().length < 6) {
      showAccountToast(context, '请输入 6 位验证码');
      return;
    }
    showAccountToast(context, '验证成功，账号已验证');
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '通用验证',
            description: '使用手机号或邮箱验证账号归属，验证结果可复用于安全设置与团队操作。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: AccountPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: RuQiSpacing.xs,
                    children: [
                      ChoiceChip(
                        label: const Text('手机号验证'),
                        selected: _mode == 0,
                        onSelected: (_) => setState(() {
                          _mode = 0;
                          _target.text = '150****9521';
                        }),
                      ),
                      ChoiceChip(
                        label: const Text('邮箱验证'),
                        selected: _mode == 1,
                        onSelected: (_) => setState(() {
                          _mode = 1;
                          _target.text = 'li***@example.com';
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: RuQiSpacing.lg),
                  TextField(
                    controller: _target,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: _mode == 0 ? '手机号' : '邮箱',
                      suffixIcon: TextButton(
                        onPressed: () =>
                            showAccountToast(context, '前往账号安全更换验证方式'),
                        child: const Text('更换'),
                      ),
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _code,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            labelText: '验证码',
                            hintText: '请输入 6 位数字验证码',
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: RuQiSpacing.sm),
                      SizedBox(
                        height: 48,
                        child: AccountOutlineButton(
                          label: _seconds > 0 ? '$_seconds 秒' : '获取验证码',
                          onPressed: _seconds > 0 ? null : _sendCode,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: RuQiSpacing.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: AccountPrimaryButton(
                      label: '验证',
                      onPressed: _verify,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          AccountPanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const AccountInfoRow(
                  icon: Icons.smartphone_rounded,
                  title: '手机号',
                  description: '150****9521 · 已验证',
                  status: AccountStatusDot(label: '已验证', filled: true),
                ),
                const Divider(height: 1),
                const AccountInfoRow(
                  icon: Icons.mail_outline_rounded,
                  title: '邮箱',
                  description: 'li***@example.com · 已验证',
                  status: AccountStatusDot(label: '已验证', filled: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
