// 团队基础设置。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';

class TeamSettingsTab extends StatelessWidget {
  const TeamSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountSectionTitle(
                title: '基础信息',
                description: '团队名称和简介会展示给团队成员。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              const TextField(
                controller: null,
                decoration: InputDecoration(
                  labelText: '团队名称',
                  hintText: '深圳XX科技有限公司',
                ),
              ),
              const SizedBox(height: RuQiSpacing.md),
              const TextField(
                controller: null,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: '团队 ID',
                  hintText: 'vugtueanfc',
                ),
              ),
              const SizedBox(height: RuQiSpacing.md),
              const TextField(
                maxLines: 3,
                controller: null,
                decoration: InputDecoration(
                  labelText: '团队简介',
                  hintText: '负责跨境店铺和供应链协作。',
                ),
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Align(
                alignment: Alignment.centerRight,
                child: AccountPrimaryButton(
                  label: '保存设置',
                  onPressed: () => showAccountToast(context, '团队设置已保存'),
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
                icon: Icons.shield_outlined,
                title: '团队安全',
                description: '团队密钥、登录策略和成员验证方式',
              ),
              Divider(height: 1),
              AccountInfoRow(
                icon: Icons.history_rounded,
                title: '操作日志',
                description: '查看团队设置和成员权限的变更记录',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
