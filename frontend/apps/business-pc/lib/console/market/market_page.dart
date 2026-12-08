// 控制台：团队可接入的应用市场。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    const apps = [
      (
        'TospinoMall',
        '面向跨境商家的店铺与站点经营平台',
        Icons.storefront_rounded,
        Color(0xFFDB2777),
        '已授权',
      ),
      (
        'TosWMS',
        '仓储、库存与出入库操作中心',
        Icons.warehouse_outlined,
        Color(0xFFEA580C),
        '已授权',
      ),
      (
        'TosERP',
        '订单、商品与供应链协同管理',
        Icons.inventory_2_outlined,
        Color(0xFF4F46E5),
        '可添加',
      ),
      (
        'Tos 快递',
        '物流轨迹与配送运单管理',
        Icons.local_shipping_outlined,
        Color(0xFFD97706),
        '可添加',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '应用市场',
            description: '管理当前团队可接入的业务应用和第三方服务。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1040
                  ? 3
                  : constraints.maxWidth >= 680
                  ? 2
                  : 1;
              final width =
                  (constraints.maxWidth - RuQiSpacing.md * (columns - 1)) /
                  columns;
              return Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  for (final (name, description, icon, color, status) in apps)
                    SizedBox(
                      width: width,
                      child: AccountPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(icon, color: color, size: 22),
                                ),
                                const SizedBox(width: RuQiSpacing.sm),
                                Expanded(
                                  child: Text(
                                    name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                AccountStatusDot(
                                  label: status,
                                  color: status == '已授权'
                                      ? accountGreen
                                      : context.accountPrimary,
                                  filled: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: RuQiSpacing.md),
                            Text(
                              description,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: accountMuted(context),
                                    height: 1.5,
                                  ),
                            ),
                            const SizedBox(height: RuQiSpacing.lg),
                            Align(
                              alignment: Alignment.centerRight,
                              child: status == '已授权'
                                  ? AccountOutlineButton(
                                      label: '管理应用',
                                      onPressed: () =>
                                          _openMarketItem(context, name),
                                    )
                                  : AccountPrimaryButton(
                                      label: '添加应用',
                                      onPressed: () =>
                                          _openMarketItem(context, name),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _openMarketItem(BuildContext context, String name) {
    if (name == 'TospinoMall') {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('TospinoMall 站点接入'),
          content: const SizedBox(width: 560, child: _StoreSetupFlow()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('稍后继续'),
            ),
            AccountPrimaryButton(
              label: '开始配置',
              onPressed: () {
                Navigator.of(dialogContext).pop();
                showAccountToast(context, '已进入 TospinoMall 站点资质配置');
              },
            ),
          ],
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('添加 $name'),
        content: Text('确认将 $name 添加到当前团队的应用市场吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: '添加应用',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              showAccountToast(context, '$name 已添加到应用市场');
            },
          ),
        ],
      ),
    );
  }
}

class _StoreSetupFlow extends StatelessWidget {
  const _StoreSetupFlow();

  @override
  Widget build(BuildContext context) {
    const steps = [('1', '站点资质'), ('2', '填写店铺信息'), ('3', '平台审核'), ('4', '完成')];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final (index, step) in steps.indexed) ...[
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: index == 0
                          ? context.accountPrimary
                          : Theme.of(context).colorScheme.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      step.$1,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: index == 0
                            ? Theme.of(context).colorScheme.onPrimary
                            : accountMuted(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(step.$2, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              if (index != steps.length - 1)
                Expanded(
                  child: Divider(
                    indent: 8,
                    endIndent: 8,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const AccountInfoRow(
          icon: Icons.verified_outlined,
          title: '站点资质',
          description: '需要提交企业主体、店铺所在地和经营类目。',
          status: AccountStatusDot(
            label: '待填写',
            color: accountOrange,
            filled: true,
          ),
        ),
      ],
    );
  }
}
