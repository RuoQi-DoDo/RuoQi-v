import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../operations_action_dialog.dart';
import '../project_settings_page/index.dart';

/// 客户应用（运营后台）——业务静态页。
class ProjectListPage extends StatelessWidget {
  const ProjectListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户应用')),
      body: const ProjectListBody(),
    );
  }
}

/// 客户应用正文（供运营后台对话框右侧内容区内嵌展示）。
class ProjectListBody extends StatelessWidget {
  const ProjectListBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            SizedBox(
              width: 260,
              child: RuQiSearchField(labelText: '应用名称', hintText: '搜索应用名称'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('新建应用'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tableWidth = constraints.maxWidth < 840
                  ? 840.0
                  : constraints.maxWidth;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: DataTable(
                    columnSpacing: 24,
                    horizontalMargin: 24,
                    columns: const [
                      DataColumn(
                        label: Text('应用名称'),
                        columnWidth: FlexColumnWidth(1.4),
                      ),
                      DataColumn(
                        label: Text('所属客户'),
                        columnWidth: FlexColumnWidth(1.6),
                      ),
                      DataColumn(
                        label: Text('状态'),
                        columnWidth: FixedColumnWidth(88),
                      ),
                      DataColumn(
                        label: Text('创建时间'),
                        columnWidth: FixedColumnWidth(168),
                      ),
                      DataColumn(
                        label: Text('操作'),
                        columnWidth: FixedColumnWidth(88),
                      ),
                    ],
                    rows: [
                      _row(
                        context,
                        '官网门户',
                        '星云科技有限公司',
                        '运行中',
                        '2024-06-01 10:00',
                      ),
                      _row(
                        context,
                        '商城小程序',
                        '蓝海贸易有限公司',
                        '运行中',
                        '2024-06-15 14:30',
                      ),
                      _row(
                        context,
                        '内部 OA 系统',
                        '星云科技有限公司',
                        '已停用',
                        '2024-03-20 09:12',
                      ),
                      _row(
                        context,
                        '数据分析平台',
                        '恒信金融服务有限公司',
                        '运行中',
                        '2024-07-02 16:45',
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  DataRow _row(
    BuildContext context,
    String name,
    String tenant,
    String status,
    String time,
  ) {
    return DataRow(
      cells: [
        DataCell(Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)),
        DataCell(Text(tenant, maxLines: 1, overflow: TextOverflow.ellipsis)),
        DataCell(Text(status, maxLines: 1, overflow: TextOverflow.ellipsis)),
        DataCell(Text(time, maxLines: 1, overflow: TextOverflow.ellipsis)),
        DataCell(
          RuQiRowActionsMenu(
            actions: [
              RuQiRowAction('查看', () {}),
              RuQiRowAction(
                '设置',
                () => showOperationsActionDialog(
                  context,
                  title: '应用设置',
                  child: const ProjectSettingsBody(),
                ),
              ),
              RuQiRowAction('删除', () {}),
            ],
          ),
        ),
      ],
    );
  }
}
