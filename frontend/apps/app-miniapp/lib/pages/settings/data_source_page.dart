import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../common/page_widgets.dart';

class DataSourcePage extends StatefulWidget {
  const DataSourcePage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const DataSourcePage());
  }

  @override
  State<DataSourcePage> createState() => _DataSourcePageState();
}

class _DataSourcePageState extends State<DataSourcePage> {
  RuoQiDataSourceMode? _selected;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selected ??=
        RuoQiDataSourceScope.maybeOf(context)?.selection.defaultMode ??
        RuoQiDataSourceMode.mock;
  }

  @override
  Widget build(BuildContext context) {
    return SharedPageFrame(
      title: '数据源',
      builder: (context) {
        final scope = RuoQiDataSourceScope.maybeOf(context);
        final selected = _selected ?? RuoQiDataSourceMode.mock;
        final changed =
            scope != null && selected != scope.selection.defaultMode;
        return ListView(
          key: const Key('data-source-page'),
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text(
                '选择本次运行使用的数据模式',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            PageListGroup(
              children: [
                _DataSourceOptionRow(
                  key: const Key('data-source-option-mock'),
                  icon: Icons.science_outlined,
                  title: '原型数据',
                  description: '使用本地演示数据',
                  selected: selected == RuoQiDataSourceMode.mock,
                  onTap: () {
                    setState(() => _selected = RuoQiDataSourceMode.mock);
                  },
                ),
                _DataSourceOptionRow(
                  key: const Key('data-source-option-development'),
                  icon: Icons.computer_outlined,
                  title: '开发环境',
                  description:
                      '连接本地开发后端（${RuoQiDataSourceEnvironment.developmentApiBaseUrl}）',
                  selected: selected == RuoQiDataSourceMode.apiDevelopment,
                  onTap: () {
                    setState(
                      () => _selected = RuoQiDataSourceMode.apiDevelopment,
                    );
                  },
                ),
                _DataSourceOptionRow(
                  key: const Key('data-source-option-test'),
                  icon: Icons.cloud_queue_outlined,
                  title: '测试环境',
                  description: '连接测试后端',
                  selected: selected == RuoQiDataSourceMode.apiTest,
                  onTap: () {
                    setState(() => _selected = RuoQiDataSourceMode.apiTest);
                  },
                ),
                _DataSourceOptionRow(
                  key: const Key('data-source-option-production'),
                  icon: Icons.cloud_done_outlined,
                  title: '生产环境',
                  description: '连接正式后端',
                  selected: selected == RuoQiDataSourceMode.apiProduction,
                  onTap: () {
                    setState(
                      () => _selected = RuoQiDataSourceMode.apiProduction,
                    );
                  },
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Text(
                selected.isMock
                    ? '优先使用原型数据；未提供原型的模块会继续使用测试环境。'
                    : switch (selected) {
                        RuoQiDataSourceMode.apiDevelopment =>
                          '连接本地开发后端（${RuoQiDataSourceEnvironment.developmentApiBaseUrl}）；未接入 API 的模块会显示待接入提示。',
                        RuoQiDataSourceMode.apiProduction =>
                          '连接正式后端，请确认当前账号和操作对象属于生产环境。',
                        _ => '连接测试后端；未接入测试环境的模块会显示待接入提示。',
                      },
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton(
                key: const Key('data-source-page-apply'),
                onPressed: changed ? () => _apply(scope) : null,
                child: const Text('应用'),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                key: const Key('data-source-page-reset'),
                onPressed: scope?.onResetMock == null
                    ? null
                    : () => _reset(scope!),
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('重置原型数据'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _apply(RuoQiDataSourceScope scope) {
    final next = scope.selection.copyWith(
      defaultMode: _selected ?? RuoQiDataSourceMode.mock,
    );
    final onChanged = scope.onChanged;
    Navigator.of(context).pop();
    if (next != scope.selection && onChanged != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onChanged(next));
    }
  }

  void _reset(RuoQiDataSourceScope scope) {
    final onReset = scope.onResetMock;
    Navigator.of(context).pop();
    if (onReset != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onReset());
    }
  }
}

class _DataSourceOptionRow extends StatelessWidget {
  const _DataSourceOptionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 68,
        child: Row(
          children: [
            const SizedBox(width: 18),
            SizedBox(
              width: 30,
              child: Icon(
                icon,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? scheme.primary : scheme.outline,
              size: 22,
            ),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}
