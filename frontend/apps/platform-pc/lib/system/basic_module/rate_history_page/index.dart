import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/shared/status_badge.dart';
import 'package:ruoqi_platform_pc/system/shared/channel_selector_dialog.dart';
import 'package:ruoqi_platform_pc/system/shared/exchange_rate_channel_controller.dart';
import 'package:ruoqi_platform_pc/system/shared/table_card.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

import 'rate_history_edit_modal.dart';
import 'rate_history_models.dart';
import 'rate_history_toast.dart';

/// 基础-汇率 业务正文。
class RateHistoryBody extends StatefulWidget {
  const RateHistoryBody({super.key, this.controller});

  final ExchangeRateChannelController? controller;

  @override
  State<RateHistoryBody> createState() => _RateHistoryBodyState();
}

class _RateHistoryBodyState extends State<RateHistoryBody> {
  ExchangeRateChannelController get _controller =>
      widget.controller ?? ExchangeRateChannelController.instance;

  Future<void> _handleAction(
    BuildContext context,
    RateHistory rate,
    String action,
  ) async {
    switch (action) {
      case '编辑':
        await showRateHistoryEditPanel(context, rate: rate);
      case '启用':
        showRateHistoryToast(context, '已启用该汇率记录');
      case '停用':
        showRateHistoryToast(context, '已停用该汇率记录');
      case '删除':
        showRateHistoryToast(context, '已删除该汇率记录');
    }
  }

  Future<void> _selectChannel() async {
    final sourceCode = await showRuoQiChannelSelectorDialog(
      context,
      title: '更换汇率渠道',
      description: '选择后，汇率页面会立即使用该渠道的数据。',
      keyPrefix: 'exchange-rate-channel',
      selectedCode: _controller.source.code,
      options: [
        for (final source in _controller.sources)
          RuoQiChannelSelectorOption(
            code: source.code,
            name: source.name,
            subtitle:
                '${source.code} · 版本 ${source.currentVersion} · ${source.rateCount} 条汇率',
            active: source.isActive,
          ),
      ],
    );
    if (!mounted ||
        sourceCode == null ||
        sourceCode == _controller.source.code) {
      return;
    }
    _controller.selectChannel(sourceCode);
    showRateHistoryToast(context, '已切换汇率渠道为 ${_controller.source.name}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final source = _controller.source;
        return ListView(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          children: [
            UserPageHeader(
              title: '汇率',
              description: '查看与维护各货币对的汇率记录。',
              actionLabel: '添加',
              onAction: () => showRateHistoryEditPanel(context),
            ),
            const SizedBox(height: RuQiSpacing.md),
            Row(
              children: [
                Text(
                  '当前·汇率渠道',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.sm),
                Icon(
                  Icons.hub_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  source.name,
                  key: const ValueKey('exchange-rate-channel-value'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  '(${source.code})',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                OutlinedButton(
                  key: const ValueKey('exchange-rate-channel-view'),
                  onPressed: _selectChannel,
                  child: const Text('更换'),
                ),
                const SizedBox(width: RuQiSpacing.md),
                Expanded(
                  child: Text(
                    '版本 ${source.currentVersion} · ${source.rateCount} 条汇率数据',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.md),
            TableCard(
              columns: const [
                (label: '汇率类型', flex: 10),
                (label: '原货币', flex: 7),
                (label: '目标货币', flex: 7),
                (label: '原汇率', flex: 8),
                (label: '汇率浮动', flex: 8),
                (label: '网站汇率', flex: 8),
                (label: '生效时间', flex: 13),
                (label: '结束时间', flex: 13),
                (label: '操作账号', flex: 9),
                (label: '状态', flex: 7),
                (label: '操作', flex: 16),
              ],
              rowCount: rateHistories.length,
              rowBuilder: (context, index) {
                final rate = rateHistories[index];
                return [
                  CellText(rate.type, strong: true),
                  CellText(rate.from, muted: true),
                  CellText(rate.to, muted: true),
                  CellText(rate.originalRate, muted: true),
                  CellText(rate.rateFloat, muted: true),
                  CellText(rate.siteRate, muted: true),
                  CellText(rate.effectiveAt, muted: true),
                  CellText(rate.expireAt, muted: true),
                  CellText(rate.account, muted: true),
                  StatusBadge(
                    label: rate.enabled ? '启用中' : '已停用',
                    tone: rate.enabled
                        ? StatusTone.success
                        : StatusTone.neutral,
                  ),
                  RuQiRowActionsMenu(
                    actions: [
                      RuQiRowAction(
                        '编辑',
                        () => _handleAction(context, rate, '编辑'),
                      ),
                      RuQiRowAction(
                        rate.enabled ? '停用' : '启用',
                        () => _handleAction(
                          context,
                          rate,
                          rate.enabled ? '停用' : '启用',
                        ),
                      ),
                      RuQiRowAction(
                        '删除',
                        () => _handleAction(context, rate, '删除'),
                      ),
                    ],
                  ),
                ];
              },
            ),
            const SizedBox(height: RuQiSpacing.md),
            UserPagination(total: 125),
          ],
        );
      },
    );
  }
}
