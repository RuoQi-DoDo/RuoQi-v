import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TaskManagementView(tenantName: defaultBusinessTenantName);
  }
}
