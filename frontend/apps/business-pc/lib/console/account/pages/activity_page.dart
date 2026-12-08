// 工作区：团队与应用动态列表。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    const entries = [
      (Icons.group_add_outlined, '陈晓 加入团队', '已接受邀请并成为项目管理员', '10 分钟前'),
      (Icons.vpn_key_outlined, '团队密钥完成轮换', '旧密钥已于今天 09:12 失效', '2 小时前'),
      (Icons.verified_user_outlined, '角色权限已更新', '项目管理员新增“应用配置”权限', '昨天 17:48'),
      (
        Icons.storefront_outlined,
        'TospinoMall 店铺审核通过',
        'AmieMall 加纳站点已完成授权',
        '2 天前',
      ),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '动态',
            description: '查看团队、成员、应用和安全设置的最近变更。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (index, entry) in entries.indexed) ...[
                  AccountInfoRow(
                    icon: entry.$1,
                    title: entry.$2,
                    description: entry.$3,
                    trailing: Text(
                      entry.$4,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: accountMuted(context)),
                    ),
                  ),
                  if (index != entries.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
