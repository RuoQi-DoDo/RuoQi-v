import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

/// 订阅计费（运营后台）——查看客户订阅产生的账单流水。
class SubscriptionBillingPage extends StatelessWidget {
  const SubscriptionBillingPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('订阅计费')),
      body: SubscriptionBillingBody(store: store),
    );
  }
}

/// 订阅计费正文（供运营后台对话框右侧内容区内嵌展示）。
class SubscriptionBillingBody extends StatefulWidget {
  const SubscriptionBillingBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<SubscriptionBillingBody> createState() =>
      _SubscriptionBillingBodyState();
}

class _SubscriptionBillingBodyState extends State<SubscriptionBillingBody> {
  final _searchController = TextEditingController();
  late OperationsStore _store;
  late bool _ownsStore;
  String _query = '';
  String _status = '全部';

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
  }

  @override
  void didUpdateWidget(covariant SubscriptionBillingBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final records = _store.billingRecords
            .where(
              (item) =>
                  (_status == '全部' || item.status == _status) &&
                  _matchesBilling(item, _query),
            )
            .toList(growable: false);
        final paidTotal = _store.billingRecords
            .where((item) => item.status == '已支付')
            .fold<int>(0, (sum, item) => sum + item.amount);
        final pendingCount = _store.billingRecords
            .where((item) => item.status != '已支付')
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '订阅计费',
                description: '查看客户订阅产生的扣费、续费和套餐变更账单流水。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '已支付金额',
                    value: '¥ $paidTotal',
                    note: '历史账单累计实付',
                    highlight: paidTotal > 0,
                  ),
                  ReviewMetricCard(
                    label: '账单总数',
                    value: '${_store.billingRecords.length}',
                    note: '续费、变更与补差账单',
                  ),
                  ReviewMetricCard(
                    label: '待支付账单',
                    value: '$pendingCount',
                    note: '等待客户确认或支付',
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(RuQiSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AccountSectionTitle(
                            title: '计费记录',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${_store.billingRecords.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: RuQiSearchField(
                                  key: const ValueKey('billing-record-search'),
                                  hintText: '搜索账单、客户、应用、套餐或计费方式',
                                  controller: _searchController,
                                  onChanged: (value) =>
                                      setState(() => _query = value.trim()),
                                ),
                              ),
                              const SizedBox(width: RuQiSpacing.sm),
                              OutlinedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _query = '';
                                    _status = '全部';
                                  });
                                },
                                child: const Text('重置'),
                              ),
                            ],
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in const ['全部', '已支付', '待支付'])
                                ChoiceChip(
                                  label: Text(status),
                                  selected: _status == status,
                                  onSelected: (_) =>
                                      setState(() => _status = status),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (records.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.description_outlined,
                        title: '暂无匹配的计费记录',
                        description: '调整搜索关键词或账单状态后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [18, 24, 14, 12, 14, 18],
                        labels: ['时间', '客户', '应用', '金额', '状态', '方式'],
                      ),
                      for (final (index, item) in records.indexed)
                        AccountTableRow(
                          key: ValueKey('billing-record-${item.id}'),
                          flex: const [18, 24, 14, 12, 14, 18],
                          showDivider: index != records.length - 1,
                          cells: [
                            Text(
                              item.date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text('¥ ${item.amount}'),
                            AccountStatusDot(
                              label: item.status,
                              color: item.status == '已支付'
                                  ? accountGreen
                                  : accountOrange,
                              filled: true,
                            ),
                            Text(
                              item.method,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _matchesBilling(OperationsBillingRecord item, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      item.id,
      item.customerName,
      item.appName,
      item.plan,
      item.status,
      item.method,
    ].any((text) => text.toLowerCase().contains(value));
  }
}
