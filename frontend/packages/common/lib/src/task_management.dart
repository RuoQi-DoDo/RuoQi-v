import 'package:material_ui/material_ui.dart';

import 'activity_feed.dart';
import 'tenant_context.dart';
import 'theme/extension.dart';
import 'theme/tokens.dart';

const _currentUser = '李明';
const _currentUserAccount = 'Account:main';

enum _TaskScope { assigned, created, all }

enum _TaskView { list, create, detail, edit }

enum _TaskStatus { pending, processing, completed, closed }

class _TaskItem {
  const _TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.creator,
    required this.creatorAccount,
    required this.assignee,
    required this.assigneeAccount,
    required this.createdAt,
    required this.statusChangedAt,
    required this.dueAt,
    required this.team,
    required this.project,
    this.tenantName = defaultBusinessTenantName,
  });

  final int id;
  final String title;
  final String description;
  final _TaskStatus status;
  final String creator;
  final String creatorAccount;
  final String assignee;
  final String assigneeAccount;
  final String createdAt;
  final String statusChangedAt;
  final String dueAt;
  final String team;
  final String project;
  final String tenantName;

  _TaskItem copyWith({
    String? title,
    String? description,
    _TaskStatus? status,
    String? assignee,
    String? assigneeAccount,
    String? statusChangedAt,
    String? dueAt,
    String? team,
    String? project,
    String? tenantName,
  }) {
    return _TaskItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      creator: creator,
      creatorAccount: creatorAccount,
      assignee: assignee ?? this.assignee,
      assigneeAccount: assigneeAccount ?? this.assigneeAccount,
      createdAt: createdAt,
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      dueAt: dueAt ?? this.dueAt,
      team: team ?? this.team,
      project: project ?? this.project,
      tenantName: tenantName ?? this.tenantName,
    );
  }
}

class _TaskDraft {
  const _TaskDraft({
    required this.title,
    required this.description,
    required this.assignee,
    required this.dueAt,
    required this.status,
    required this.team,
    required this.project,
  });

  final String title;
  final String description;
  final String assignee;
  final String dueAt;
  final _TaskStatus status;
  final String team;
  final String project;
}

class _TaskComment {
  const _TaskComment({
    required this.author,
    required this.content,
    required this.createdAt,
  });

  final String author;
  final String content;
  final String createdAt;
}

/// 平台端与业务端共享的任务状态。
///
/// 业务端「任务」只展示当前租户数据；商业运营「协作 / 任务」查看全租户，
/// 并通过 [TenantTaskManagementView] 向指定租户分发任务。
class TaskManagementStore extends ChangeNotifier {
  TaskManagementStore({ConsoleActivityStore? activityStore})
    : _tasks = List.of(_initialTasks),
      activityStore = activityStore ?? ConsoleActivityStore.shared {
    for (final entry in _initialComments.entries) {
      _comments[entry.key] = List.of(entry.value);
    }
  }

  static final TaskManagementStore shared = TaskManagementStore();

  final List<_TaskItem> _tasks;
  final Map<int, List<_TaskComment>> _comments = {};
  final ConsoleActivityStore activityStore;

  int get taskCount => _tasks.length;

  int taskCountForTenant(String tenantName) {
    return _tasks.where((task) => task.tenantName == tenantName).length;
  }

  List<String> get taskTitles {
    return _tasks.map((task) => task.title).toList(growable: false);
  }

  List<String> commentsFor(int taskId) {
    return (_comments[taskId] ?? const <_TaskComment>[])
        .map((comment) => comment.content)
        .toList(growable: false);
  }

  _TaskItem? _taskById(int id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  _TaskItem _createTask(
    _TaskDraft draft, {
    String tenantName = defaultBusinessTenantName,
  }) {
    final nextId =
        _tasks.fold<int>(
          0,
          (maxId, task) => task.id > maxId ? task.id : maxId,
        ) +
        1;
    final task = _TaskItem(
      id: nextId,
      title: draft.title,
      description: draft.description,
      status: draft.status,
      creator: _currentUser,
      creatorAccount: _currentUserAccount,
      assignee: draft.assignee,
      assigneeAccount: draft.assignee == _currentUser
          ? _currentUserAccount
          : 'Account:member',
      createdAt: '2026-12-08 10:30:00',
      statusChangedAt: '2026-12-08 10:30:00',
      dueAt: draft.dueAt,
      team: draft.team,
      project: draft.project,
      tenantName: tenantName,
    );
    _tasks.insert(0, task);
    activityStore.record(
      icon: Icons.assignment_outlined,
      title: '创建任务「${task.title}」',
      description: '指派给 ${task.assignee} · ${task.project}',
      tenantName: tenantName,
    );
    notifyListeners();
    return task;
  }

  _TaskItem? _updateTask(int id, _TaskDraft draft) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0) return null;
    final current = _tasks[index];
    final updated = current.copyWith(
      title: draft.title,
      description: draft.description,
      status: draft.status,
      assignee: draft.assignee,
      assigneeAccount: draft.assignee == _currentUser
          ? _currentUserAccount
          : 'Account:member',
      statusChangedAt: '2026-12-08 10:30:00',
      dueAt: draft.dueAt,
      team: draft.team,
      project: draft.project,
    );
    _tasks[index] = updated;
    activityStore.record(
      icon: Icons.edit_note_rounded,
      title: '更新任务「${updated.title}」',
      description: '状态：${updated.status.label} · 指派给 ${updated.assignee}',
      tenantName: updated.tenantName,
    );
    notifyListeners();
    return updated;
  }

  void _deleteTask(int id) {
    final task = _taskById(id);
    if (task == null) return;
    _tasks.removeWhere((item) => item.id == id);
    _comments.remove(id);
    activityStore.record(
      icon: Icons.delete_outline_rounded,
      title: '删除任务「${task.title}」',
      description: '任务已从${task.project}移除',
      tenantName: task.tenantName,
    );
    notifyListeners();
  }

  void _deleteTasks(Set<int> ids) {
    if (ids.isEmpty) return;
    final selected = [
      for (final task in _tasks)
        if (ids.contains(task.id)) task,
    ];
    if (selected.isEmpty) return;
    _tasks.removeWhere((task) => ids.contains(task.id));
    for (final id in ids) {
      _comments.remove(id);
    }
    activityStore.record(
      icon: Icons.delete_sweep_outlined,
      title: '批量删除 ${selected.length} 个任务',
      description: selected.take(3).map((task) => task.title).join('、'),
      tenantName: selected.map((task) => task.tenantName).firstOrNull ?? '',
    );
    notifyListeners();
  }

  _TaskItem _distributeTask({
    required String tenantName,
    required String title,
    required String description,
    required String assignee,
    required String dueAt,
    required String project,
  }) {
    final nextId =
        _tasks.fold<int>(
          0,
          (maxId, task) => task.id > maxId ? task.id : maxId,
        ) +
        1;
    final task = _TaskItem(
      id: nextId,
      title: title.trim(),
      description: description.trim().isEmpty
          ? '请按平台要求完成任务。'
          : description.trim(),
      status: _TaskStatus.pending,
      creator: '平台商业运营',
      creatorAccount: 'Account:platform-operations',
      assignee: assignee.trim().isEmpty ? '租户管理员' : assignee.trim(),
      assigneeAccount: 'Account:tenant-admin',
      createdAt: '刚刚',
      statusChangedAt: '刚刚',
      dueAt: dueAt.trim().isEmpty ? '未设置' : dueAt.trim(),
      team: tenantName,
      project: project.trim().isEmpty ? '平台任务' : project.trim(),
      tenantName: tenantName,
    );
    _tasks.insert(0, task);
    activityStore.record(
      icon: Icons.send_outlined,
      title: '向租户分发任务「${task.title}」',
      description: '${task.assignee} · ${task.project} · 截止 ${task.dueAt}',
      tenantName: tenantName,
    );
    notifyListeners();
    return task;
  }

  void _addComment(int taskId, String content) {
    final task = _taskById(taskId);
    final value = content.trim();
    if (task == null || value.isEmpty) return;
    final existing = _comments[taskId] ?? const <_TaskComment>[];
    _comments[taskId] = [
      ...existing,
      _TaskComment(
        author: _currentUser,
        content: value,
        createdAt: '2026-12-08 10:30',
      ),
    ];
    activityStore.record(
      icon: Icons.chat_bubble_outline_rounded,
      title: '评论任务「${task.title}」',
      description: value,
      tenantName: task.tenantName,
    );
    notifyListeners();
  }
}

/// 控制台任务管理正文，供平台端与业务端共用。
class TaskManagementView extends StatefulWidget {
  const TaskManagementView({super.key, this.store, this.tenantName});

  final TaskManagementStore? store;
  final String? tenantName;

  @override
  State<TaskManagementView> createState() => _TaskManagementViewState();
}

class _TaskManagementViewState extends State<TaskManagementView> {
  late TaskManagementStore _store;
  _TaskScope _scope = _TaskScope.assigned;
  _TaskView _view = _TaskView.list;
  _TaskItem? _activeTask;
  String _search = '';
  _TaskStatus? _statusFilter;
  final Set<int> _selectedIds = {};

  List<_TaskItem> get _tasks {
    final tenantName = widget.tenantName;
    if (tenantName == null) return _store._tasks;
    return _store._tasks
        .where((task) => task.tenantName == tenantName)
        .toList(growable: false);
  }

  Map<int, List<_TaskComment>> get _comments => _store._comments;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? TaskManagementStore.shared;
    _store.addListener(_onStoreChanged);
  }

  @override
  void didUpdateWidget(covariant TaskManagementView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextStore = widget.store ?? TaskManagementStore.shared;
    if (nextStore == _store) return;
    _store.removeListener(_onStoreChanged);
    _store = nextStore;
    _store.addListener(_onStoreChanged);
    _activeTask = _activeTask == null
        ? null
        : _store._taskById(_activeTask!.id);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (!mounted) return;
    setState(() {
      final current = _activeTask;
      if (current == null) return;
      final updated = _store._taskById(current.id);
      if (updated == null) {
        _activeTask = null;
        if (_view == _TaskView.detail || _view == _TaskView.edit) {
          _view = _TaskView.list;
        }
      } else {
        _activeTask = updated;
      }
    });
  }

  int get _assignedCount =>
      _tasks.where((task) => task.assignee == _currentUser).length;
  int get _createdCount =>
      _tasks.where((task) => task.creator == _currentUser).length;

  List<_TaskItem> get _visibleTasks {
    final scoped = switch (_scope) {
      _TaskScope.assigned => _tasks.where(
        (task) => task.assignee == _currentUser,
      ),
      _TaskScope.created => _tasks.where(
        (task) => task.creator == _currentUser,
      ),
      _TaskScope.all => _tasks,
    };
    final keyword = _search.trim().toLowerCase();
    return scoped.where((task) {
      final matchesStatus =
          _statusFilter == null || task.status == _statusFilter;
      final matchesSearch =
          keyword.isEmpty ||
          task.title.toLowerCase().contains(keyword) ||
          task.creator.toLowerCase().contains(keyword) ||
          task.assignee.toLowerCase().contains(keyword) ||
          task.project.toLowerCase().contains(keyword);
      return matchesStatus && matchesSearch;
    }).toList();
  }

  void _openScope(_TaskScope scope) {
    setState(() {
      _scope = scope;
      _view = _TaskView.list;
      _activeTask = null;
      _selectedIds.clear();
    });
  }

  void _openCreate() {
    setState(() {
      _view = _TaskView.create;
      _activeTask = null;
    });
  }

  void _openDetail(_TaskItem task) {
    setState(() {
      _activeTask = task;
      _view = _TaskView.detail;
    });
  }

  void _openEdit(_TaskItem task) {
    setState(() {
      _activeTask = task;
      _view = _TaskView.edit;
    });
  }

  void _saveTask(_TaskDraft draft) {
    if (_view == _TaskView.create) {
      _store._createTask(
        draft,
        tenantName: widget.tenantName ?? defaultBusinessTenantName,
      );
      setState(() {
        _scope = _TaskScope.created;
        _view = _TaskView.list;
        _selectedIds.clear();
      });
      _showToast('任务已创建');
      return;
    }

    final current = _activeTask;
    if (current == null) return;
    final updated = _store._updateTask(current.id, draft);
    if (updated == null) return;
    setState(() {
      _activeTask = updated;
      _view = _TaskView.detail;
    });
    _showToast('任务已更新');
  }

  Future<void> _deleteTask(_TaskItem task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除任务'),
        content: const Text('删除后不可恢复，你确定要删除此任务吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _store._deleteTask(task.id);
    setState(() {
      _selectedIds.remove(task.id);
      if (_activeTask?.id == task.id) {
        _activeTask = null;
        _view = _TaskView.list;
      }
    });
    _showToast('任务已删除');
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('删除 ${_selectedIds.length} 个任务'),
        content: const Text('删除后不可恢复，你确定要删除选中的任务吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _store._deleteTasks(_selectedIds);
    setState(() {
      _selectedIds.clear();
    });
    _showToast('选中任务已删除');
  }

  void _addComment(String content) {
    final task = _activeTask;
    if (task == null || content.trim().isEmpty) return;
    _store._addComment(task.id, content);
    _showToast('评论已发布');
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TaskSidebar(
          scope: _scope,
          view: _view,
          assignedCount: _assignedCount,
          createdCount: _createdCount,
          allCount: _tasks.length,
          onScopeSelected: _openScope,
          onCreate: _openCreate,
        ),
        Expanded(
          child: switch (_view) {
            _TaskView.list => _buildList(),
            _TaskView.create => _TaskEditor(
              onCancel: () => _openScope(_scope),
              onSave: _saveTask,
            ),
            _TaskView.detail => _buildDetail(_activeTask!),
            _TaskView.edit => _TaskEditor(
              task: _activeTask,
              onCancel: () => _openDetail(_activeTask!),
              onSave: _saveTask,
            ),
          },
        ),
      ],
    );
  }

  Widget _buildList() {
    final tasks = _visibleTasks;
    final theme = Theme.of(context);
    final muted =
        theme.extension<RuQiThemeExtension>()?.inkMuted ??
        theme.colorScheme.onSurfaceVariant;
    final allSelected =
        tasks.isNotEmpty &&
        tasks.every((task) => _selectedIds.contains(task.id));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _scope.label,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '共计 ${tasks.length} 条${_scope.description}',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: RuQiSpacing.md),
          Wrap(
            spacing: RuQiSpacing.sm,
            runSpacing: RuQiSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 260,
                height: 36,
                child: TextField(
                  key: const ValueKey('task-search-field'),
                  onChanged: (value) => setState(() => _search = value),
                  decoration: const InputDecoration(
                    hintText: '搜索任务标题、人员或项目',
                    prefixIcon: Icon(Icons.search_rounded, size: 17),
                  ),
                ),
              ),
              SizedBox(
                width: 150,
                child: DropdownButtonFormField<_TaskStatus?>(
                  key: ValueKey('task-status-filter-${_statusFilter?.name}'),
                  initialValue: _statusFilter,
                  isExpanded: true,
                  hint: const Text('全部状态'),
                  decoration: const InputDecoration(isDense: true),
                  items: [
                    const DropdownMenuItem<_TaskStatus?>(
                      value: null,
                      child: Text('全部状态'),
                    ),
                    for (final status in _TaskStatus.values)
                      DropdownMenuItem<_TaskStatus?>(
                        value: status,
                        child: Text(status.label),
                      ),
                  ],
                  onChanged: (value) => setState(() => _statusFilter = value),
                ),
              ),
              if (_selectedIds.isNotEmpty) ...[
                Text(
                  '已选 ${_selectedIds.length}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(_selectedIds.clear),
                  child: const Text('清空'),
                ),
                TextButton(
                  key: const ValueKey('task-delete-selected'),
                  onPressed: _deleteSelected,
                  child: const Text('删除选中'),
                ),
              ],
            ],
          ),
          const SizedBox(height: RuQiSpacing.sm),
          _TaskTable(
            tasks: tasks,
            selectedIds: _selectedIds,
            allSelected: allSelected,
            onToggle: (task) {
              setState(() {
                if (!_selectedIds.add(task.id)) {
                  _selectedIds.remove(task.id);
                }
              });
            },
            onToggleAll: () {
              setState(() {
                if (allSelected) {
                  for (final task in tasks) {
                    _selectedIds.remove(task.id);
                  }
                } else {
                  _selectedIds.addAll(tasks.map((task) => task.id));
                }
              });
            },
            onDetail: _openDetail,
            onEdit: _openEdit,
            onDelete: _deleteTask,
          ),
          const SizedBox(height: RuQiSpacing.sm),
          _TaskPagination(total: tasks.length),
        ],
      ),
    );
  }

  Widget _buildDetail(_TaskItem task) {
    final theme = Theme.of(context);
    final muted =
        theme.extension<RuQiThemeExtension>()?.inkMuted ??
        theme.colorScheme.onSurfaceVariant;
    final comments = _comments[task.id] ?? const [];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _openScope(_scope),
              icon: const Icon(Icons.arrow_back_rounded, size: 17),
              label: const Text('返回任务列表'),
            ),
          ),
          const SizedBox(height: RuQiSpacing.xs),
          _TaskPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _TaskStatusBadge(status: task.status),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('task-detail-edit'),
                      onPressed: () => _openEdit(task),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('编辑'),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.lg),
                const _SectionTitle('任务描述'),
                const SizedBox(height: RuQiSpacing.xs),
                Text(
                  task.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                _DetailRow(
                  label: '指派给',
                  child: _PersonCell(
                    name: task.assignee,
                    account: task.assigneeAccount,
                  ),
                ),
                _DetailRow(label: '截止时间', child: Text(task.dueAt)),
                _DetailRow(
                  label: '状态',
                  child: _TaskStatusBadge(status: task.status),
                ),
                _DetailRow(label: '关联团队', child: Text(task.team)),
                _DetailRow(
                  label: '关联项目',
                  child: Text(
                    task.project,
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                const Divider(),
                const SizedBox(height: RuQiSpacing.md),
                const _SectionTitle('评论'),
                const SizedBox(height: RuQiSpacing.sm),
                if (comments.isEmpty)
                  Text(
                    '暂无评论，发布第一条任务评论。',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  )
                else
                  for (final comment in comments) _CommentRow(comment: comment),
                const SizedBox(height: RuQiSpacing.sm),
                _CommentComposer(onSubmit: _addComment),
                const SizedBox(height: RuQiSpacing.lg),
                const Divider(),
                const SizedBox(height: RuQiSpacing.md),
                const _SectionTitle('任务活动'),
                const SizedBox(height: RuQiSpacing.xs),
                _ActivityRow(
                  actor: task.creator,
                  action: '将状态从待处理变更为${task.status.label}',
                  time: task.statusChangedAt,
                ),
                _ActivityRow(
                  actor: task.creator,
                  action: '创建了任务',
                  time: task.createdAt,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 商业运营视角的租户任务列表，支持查看全租户任务并分发新任务。
class TenantTaskManagementView extends StatefulWidget {
  const TenantTaskManagementView({
    super.key,
    this.store,
    this.tenants = const [],
  });

  final TaskManagementStore? store;
  final List<String> tenants;

  @override
  State<TenantTaskManagementView> createState() =>
      _TenantTaskManagementViewState();
}

class _TenantTaskManagementViewState extends State<TenantTaskManagementView> {
  late TaskManagementStore _store;
  String _query = '';
  String _tenantFilter = '全部租户';
  _TaskStatus? _statusFilter;

  List<String> get _tenants {
    if (widget.tenants.isNotEmpty) return widget.tenants;
    return {
      for (final task in _store._tasks)
        if (task.tenantName.isNotEmpty) task.tenantName,
    }.toList(growable: false);
  }

  List<_TaskItem> get _filteredTasks {
    final keyword = _query.trim().toLowerCase();
    return _store._tasks
        .where((task) {
          final matchesTenant =
              _tenantFilter == '全部租户' || task.tenantName == _tenantFilter;
          final matchesStatus =
              _statusFilter == null || task.status == _statusFilter;
          final matchesSearch =
              keyword.isEmpty ||
              task.title.toLowerCase().contains(keyword) ||
              task.description.toLowerCase().contains(keyword) ||
              task.tenantName.toLowerCase().contains(keyword) ||
              task.assignee.toLowerCase().contains(keyword) ||
              task.project.toLowerCase().contains(keyword);
          return matchesTenant && matchesStatus && matchesSearch;
        })
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? TaskManagementStore.shared;
    _store.addListener(_onStoreChanged);
  }

  @override
  void didUpdateWidget(covariant TenantTaskManagementView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextStore = widget.store ?? TaskManagementStore.shared;
    if (nextStore == _store) return;
    _store.removeListener(_onStoreChanged);
    _store = nextStore;
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _filteredTasks;
    final pending = _store._tasks
        .where((task) => task.status == _TaskStatus.pending)
        .length;
    final processing = _store._tasks
        .where((task) => task.status == _TaskStatus.processing)
        .length;
    final closed = _store._tasks
        .where((task) => task.status == _TaskStatus.closed)
        .length;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TenantTaskSidebar(
          total: _store._tasks.length,
          pending: pending,
          processing: processing,
          completed: _store._tasks
              .where((task) => task.status == _TaskStatus.completed)
              .length,
          closed: closed,
          selectedStatus: _statusFilter,
          onStatusSelected: (status) => setState(() => _statusFilter = status),
          onDistribute: _distributeTask,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '租户任务',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '查看所有租户的任务进度，并向指定租户分发协作任务。',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      key: const ValueKey('tenant-task-distribute-top'),
                      onPressed: _distributeTask,
                      icon: const Icon(Icons.send_outlined, size: 17),
                      label: const Text('分发任务'),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.md),
                Wrap(
                  spacing: RuQiSpacing.sm,
                  runSpacing: RuQiSpacing.sm,
                  children: [
                    _TenantTaskMetric(
                      label: '租户数量',
                      value: '${_tenants.length}',
                    ),
                    _TenantTaskMetric(
                      label: '任务总数',
                      value: '${_store._tasks.length}',
                    ),
                    _TenantTaskMetric(
                      label: '待处理',
                      value: '$pending',
                      highlight: pending > 0,
                    ),
                    _TenantTaskMetric(label: '处理中', value: '$processing'),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.md),
                Material(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(RuQiSpacing.md),
                        child: Wrap(
                          spacing: RuQiSpacing.sm,
                          runSpacing: RuQiSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 280,
                              child: TextField(
                                key: const ValueKey('tenant-task-search'),
                                onChanged: (value) =>
                                    setState(() => _query = value),
                                decoration: const InputDecoration(
                                  hintText: '搜索任务、租户、指派对象或项目',
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    size: 17,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 210,
                              child: DropdownButtonFormField<String>(
                                key: const ValueKey(
                                  'tenant-task-tenant-filter',
                                ),
                                initialValue: _tenantFilter,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: '所属租户',
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: '全部租户',
                                    child: Text('全部租户'),
                                  ),
                                  for (final tenant in _tenants)
                                    DropdownMenuItem(
                                      value: tenant,
                                      child: Text(
                                        tenant,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _tenantFilter = value);
                                  }
                                },
                              ),
                            ),
                            Text(
                              '筛选结果 ${tasks.length} 条',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      if (tasks.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 72),
                          child: Center(child: Text('暂无符合条件的租户任务')),
                        )
                      else
                        for (final (index, task) in tasks.indexed) ...[
                          _TenantTaskRow(
                            key: ValueKey('tenant-task-row-${task.id}'),
                            task: task,
                            onTap: () => _showTaskDetail(task),
                          ),
                          if (index != tasks.length - 1)
                            const Divider(height: 1),
                        ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _distributeTask() async {
    final tenants = _tenants;
    if (tenants.isEmpty) return;
    final draft = await showDialog<_TaskDistributionDraft>(
      context: context,
      builder: (_) => _TenantTaskDistributionDialog(
        tenants: tenants,
        initialTenant: tenants.first,
      ),
    );
    if (draft == null || !mounted) return;

    _store._distributeTask(
      tenantName: draft.tenantName,
      title: draft.title,
      description: draft.description,
      assignee: draft.assignee,
      dueAt: draft.dueAt,
      project: draft.project,
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('任务已分发给 ${draft.tenantName}')));
  }

  void _showTaskDetail(_TaskItem task) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(task.title),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DetailRow(label: '所属租户', child: Text(task.tenantName)),
              _DetailRow(
                label: '状态',
                child: _TaskStatusBadge(status: task.status),
              ),
              _DetailRow(label: '指派给', child: Text(task.assignee)),
              _DetailRow(label: '截止时间', child: Text(task.dueAt)),
              _DetailRow(label: '关联项目', child: Text(task.project)),
              _DetailRow(label: '创建者', child: Text(task.creator)),
              const SizedBox(height: RuQiSpacing.md),
              const _SectionTitle('任务说明'),
              const SizedBox(height: RuQiSpacing.xs),
              Text(task.description),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}

class _TaskDistributionDraft {
  const _TaskDistributionDraft({
    required this.tenantName,
    required this.title,
    required this.description,
    required this.assignee,
    required this.dueAt,
    required this.project,
  });

  final String tenantName;
  final String title;
  final String description;
  final String assignee;
  final String dueAt;
  final String project;
}

class _TenantTaskDistributionDialog extends StatefulWidget {
  const _TenantTaskDistributionDialog({
    required this.tenants,
    required this.initialTenant,
  });

  final List<String> tenants;
  final String initialTenant;

  @override
  State<_TenantTaskDistributionDialog> createState() =>
      _TenantTaskDistributionDialogState();
}

class _TenantTaskDistributionDialogState
    extends State<_TenantTaskDistributionDialog> {
  late String _selectedTenant;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _assigneeController;
  late final TextEditingController _dueController;
  late final TextEditingController _projectController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedTenant = widget.initialTenant;
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _assigneeController = TextEditingController(text: '租户管理员');
    _dueController = TextEditingController(text: '2026-12-20 18:00');
    _projectController = TextEditingController(text: '平台任务');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assigneeController.dispose();
    _dueController.dispose();
    _projectController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = '请输入任务标题');
      return;
    }
    Navigator.of(context).pop(
      _TaskDistributionDraft(
        tenantName: _selectedTenant,
        title: title,
        description: _descriptionController.text.trim(),
        assignee: _assigneeController.text.trim(),
        dueAt: _dueController.text.trim(),
        project: _projectController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('分发任务'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                key: const ValueKey('tenant-task-distribute-tenant'),
                initialValue: _selectedTenant,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: '分发给租户',
                  helperText: '任务会同步到对应租户的业务端任务列表',
                ),
                items: [
                  for (final tenant in widget.tenants)
                    DropdownMenuItem(
                      value: tenant,
                      child: Text(tenant, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedTenant = value);
                  }
                },
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextField(
                key: const ValueKey('tenant-task-distribute-title'),
                controller: _titleController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: '任务标题',
                  errorText: _errorText,
                ),
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextField(
                key: const ValueKey('tenant-task-distribute-description'),
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: '任务说明'),
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextField(
                key: const ValueKey('tenant-task-distribute-assignee'),
                controller: _assigneeController,
                decoration: const InputDecoration(labelText: '指派对象'),
              ),
              const SizedBox(height: RuQiSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('tenant-task-distribute-due'),
                      controller: _dueController,
                      decoration: const InputDecoration(labelText: '截止时间'),
                    ),
                  ),
                  const SizedBox(width: RuQiSpacing.sm),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('tenant-task-distribute-project'),
                      controller: _projectController,
                      decoration: const InputDecoration(labelText: '关联项目'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey('tenant-task-distribute-confirm'),
          onPressed: _submit,
          child: const Text('确认分发'),
        ),
      ],
    );
  }
}

class _TenantTaskSidebar extends StatelessWidget {
  const _TenantTaskSidebar({
    required this.total,
    required this.pending,
    required this.processing,
    required this.completed,
    required this.closed,
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.onDistribute,
  });

  final int total;
  final int pending;
  final int processing;
  final int completed;
  final int closed;
  final _TaskStatus? selectedStatus;
  final ValueChanged<_TaskStatus?> onStatusSelected;
  final VoidCallback onDistribute;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
        children: [
          _TaskNavItem(
            key: const ValueKey('tenant-task-scope-all'),
            label: '全部租户任务',
            count: total,
            selected: selectedStatus == null,
            onTap: () => onStatusSelected(null),
          ),
          _TaskNavItem(
            key: const ValueKey('tenant-task-scope-pending'),
            label: '待处理',
            count: pending,
            selected: selectedStatus == _TaskStatus.pending,
            onTap: () => onStatusSelected(_TaskStatus.pending),
          ),
          _TaskNavItem(
            key: const ValueKey('tenant-task-scope-processing'),
            label: '处理中',
            count: processing,
            selected: selectedStatus == _TaskStatus.processing,
            onTap: () => onStatusSelected(_TaskStatus.processing),
          ),
          _TaskNavItem(
            key: const ValueKey('tenant-task-scope-completed'),
            label: '已完成',
            count: completed,
            selected: selectedStatus == _TaskStatus.completed,
            onTap: () => onStatusSelected(_TaskStatus.completed),
          ),
          _TaskNavItem(
            key: const ValueKey('tenant-task-scope-closed'),
            label: '关闭',
            count: closed,
            selected: selectedStatus == _TaskStatus.closed,
            onTap: () => onStatusSelected(_TaskStatus.closed),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilledButton.icon(
              key: const ValueKey('tenant-task-distribute'),
              onPressed: onDistribute,
              icon: const Icon(Icons.send_outlined, size: 17),
              label: const Text('分发任务'),
            ),
          ),
        ],
      ),
    );
  }
}

class _TenantTaskMetric extends StatelessWidget {
  const _TenantTaskMetric({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 150,
      padding: const EdgeInsets.all(RuQiSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: highlight
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TenantTaskRow extends StatelessWidget {
  const _TenantTaskRow({super.key, required this.task, required this.onTap});

  final _TaskItem task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${task.project} · 创建者 ${task.creator}',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.tenantName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    task.team,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            SizedBox(width: 90, child: _TaskStatusBadge(status: task.status)),
            const SizedBox(width: RuQiSpacing.sm),
            SizedBox(
              width: 100,
              child: Text(
                task.assignee,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            SizedBox(
              width: 132,
              child: Text(
                task.dueAt,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskSidebar extends StatelessWidget {
  const _TaskSidebar({
    required this.scope,
    required this.view,
    required this.assignedCount,
    required this.createdCount,
    required this.allCount,
    required this.onScopeSelected,
    required this.onCreate,
  });

  final _TaskScope scope;
  final _TaskView view;
  final int assignedCount;
  final int createdCount;
  final int allCount;
  final ValueChanged<_TaskScope> onScopeSelected;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
              children: [
                _TaskNavItem(
                  key: const ValueKey('task-scope-assigned'),
                  label: '任务（指派给我）',
                  count: assignedCount,
                  selected:
                      view == _TaskView.list && scope == _TaskScope.assigned,
                  onTap: () => onScopeSelected(_TaskScope.assigned),
                ),
                _TaskNavItem(
                  key: const ValueKey('task-scope-created'),
                  label: '我创建的',
                  count: createdCount,
                  selected:
                      view == _TaskView.list && scope == _TaskScope.created,
                  onTap: () => onScopeSelected(_TaskScope.created),
                ),
                _TaskNavItem(
                  key: const ValueKey('task-scope-all'),
                  label: '全部任务',
                  count: allCount,
                  selected: view == _TaskView.list && scope == _TaskScope.all,
                  onTap: () => onScopeSelected(_TaskScope.all),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilledButton.icon(
                    key: const ValueKey('task-create-button'),
                    onPressed: onCreate,
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('创建任务'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskNavItem extends StatelessWidget {
  const _TaskNavItem({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected
            ? theme.colorScheme.surfaceContainerHigh
            : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '$count',
                  style: theme.textTheme.bodySmall?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskTable extends StatelessWidget {
  const _TaskTable({
    required this.tasks,
    required this.selectedIds,
    required this.allSelected,
    required this.onToggle,
    required this.onToggleAll,
    required this.onDetail,
    required this.onEdit,
    required this.onDelete,
  });

  final List<_TaskItem> tasks;
  final Set<int> selectedIds;
  final bool allSelected;
  final ValueChanged<_TaskItem> onToggle;
  final VoidCallback onToggleAll;
  final ValueChanged<_TaskItem> onDetail;
  final ValueChanged<_TaskItem> onEdit;
  final ValueChanged<_TaskItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 1120
            ? 1120.0
            : constraints.maxWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Material(
              color: theme.brightness == Brightness.dark
                  ? theme.colorScheme.surfaceContainerLow
                  : theme.colorScheme.surfaceContainerLowest,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                children: [
                  _TaskTableRow(
                    header: true,
                    selected: allSelected,
                    onSelected: onToggleAll,
                    cells: const [
                      '任务标题',
                      '状态',
                      '创建者',
                      '创建时间',
                      '指派给',
                      '状态变更时间',
                      '关联项目',
                      '操作',
                    ],
                  ),
                  if (tasks.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 72),
                      child: Column(
                        children: [
                          Icon(
                            Icons.task_alt_rounded,
                            size: 34,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          const Text('暂无任务'),
                        ],
                      ),
                    )
                  else
                    for (final (index, task) in tasks.indexed)
                      _TaskTableRow(
                        selected: selectedIds.contains(task.id),
                        onSelected: () => onToggle(task),
                        showDivider: index != tasks.length - 1,
                        cells: [
                          InkWell(
                            onTap: () => onDetail(task),
                            child: Text(
                              task.title,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          _TaskStatusBadge(status: task.status),
                          _PersonCell(
                            name: task.creator,
                            account: task.creatorAccount,
                            compact: true,
                          ),
                          _DateTimeText(value: task.createdAt),
                          _PersonCell(
                            name: task.assignee,
                            account: task.assigneeAccount,
                            compact: true,
                          ),
                          _DateTimeText(value: task.statusChangedAt),
                          Text(
                            task.project,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: theme.colorScheme.primary),
                          ),
                          PopupMenuButton<String>(
                            tooltip: '任务操作',
                            icon: const Icon(
                              Icons.more_horiz_rounded,
                              size: 18,
                            ),
                            onSelected: (value) {
                              switch (value) {
                                case 'detail':
                                  onDetail(task);
                                case 'edit':
                                  onEdit(task);
                                case 'delete':
                                  onDelete(task);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'detail',
                                child: Text('任务详情'),
                              ),
                              PopupMenuItem(value: 'edit', child: Text('编辑任务')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('删除任务'),
                              ),
                            ],
                          ),
                        ],
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TaskTableRow extends StatelessWidget {
  const _TaskTableRow({
    required this.cells,
    required this.selected,
    required this.onSelected,
    this.header = false,
    this.showDivider = true,
  });

  final List<Object> cells;
  final bool selected;
  final VoidCallback onSelected;
  final bool header;
  final bool showDivider;

  static const _flex = [20, 9, 13, 14, 13, 14, 11, 5];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: selected && !header
            ? theme.colorScheme.surfaceContainerLow
            : null,
        border: showDivider
            ? Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 34,
            child: Checkbox(
              value: selected,
              onChanged: (_) => onSelected(),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
          for (final (index, cell) in cells.indexed)
            Expanded(
              flex: _flex[index],
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: header && cell is String
                    ? Text(
                        cell,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : cell is Widget
                    ? Align(alignment: Alignment.centerLeft, child: cell)
                    : Text('$cell'),
              ),
            ),
        ],
      ),
    );
  }
}

class _TaskPagination extends StatelessWidget {
  const _TaskPagination({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '共 $total 条',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Text('10 条/页'),
        for (final page in const ['1', '2', '3'])
          _PageChip(label: page, selected: page == '1'),
        const Text('前往'),
        Container(
          width: 42,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Text('1'),
        ),
        const Text('页'),
      ],
    );
  }
}

class _PageChip extends StatelessWidget {
  const _PageChip({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? theme.colorScheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: selected
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _TaskEditor extends StatefulWidget {
  const _TaskEditor({required this.onCancel, required this.onSave, this.task});

  final _TaskItem? task;
  final VoidCallback onCancel;
  final ValueChanged<_TaskDraft> onSave;

  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  late final _title = TextEditingController(text: widget.task?.title);
  late final _description = TextEditingController(
    text: widget.task?.description,
  );
  late final _assignee = TextEditingController(text: widget.task?.assignee);
  late final _dueAt = TextEditingController(text: widget.task?.dueAt);
  late final _team = TextEditingController(text: widget.task?.team);
  late final _project = TextEditingController(text: widget.task?.project);
  late _TaskStatus _status = widget.task?.status ?? _TaskStatus.pending;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _assignee.dispose();
    _dueAt.dispose();
    _team.dispose();
    _project.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请输入任务名称')));
      return;
    }
    widget.onSave(
      _TaskDraft(
        title: title,
        description: _description.text.trim().isEmpty
            ? '暂无任务描述'
            : _description.text.trim(),
        assignee: _assignee.text.trim().isEmpty
            ? _currentUser
            : _assignee.text.trim(),
        dueAt: _dueAt.text.trim().isEmpty ? '未设置' : _dueAt.text.trim(),
        status: _status,
        team: _team.text.trim().isEmpty ? '深圳XX有限责任公司' : _team.text.trim(),
        project: _project.text.trim().isEmpty ? '未关联项目' : _project.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final creating = widget.task == null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton.icon(
            onPressed: widget.onCancel,
            icon: const Icon(Icons.arrow_back_rounded, size: 17),
            label: const Text('返回'),
          ),
          const SizedBox(height: RuQiSpacing.xs),
          Text(
            creating ? '创建任务' : '编辑任务',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          _TaskPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('task-title-field'),
                  controller: _title,
                  autofocus: creating,
                  decoration: const InputDecoration(labelText: '任务名称'),
                ),
                const SizedBox(height: RuQiSpacing.md),
                TextField(
                  key: const ValueKey('task-description-field'),
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: '任务描述'),
                ),
                const SizedBox(height: RuQiSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stack = constraints.maxWidth < 620;
                    final fields = [
                      TextField(
                        key: const ValueKey('task-assignee-field'),
                        controller: _assignee,
                        decoration: const InputDecoration(labelText: '指派给'),
                      ),
                      TextField(
                        key: const ValueKey('task-due-field'),
                        controller: _dueAt,
                        decoration: const InputDecoration(
                          labelText: '截止时间',
                          hintText: '2026-12-12 18:00',
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                      ),
                    ];
                    if (stack) {
                      return Column(
                        children: [
                          fields[0],
                          const SizedBox(height: RuQiSpacing.md),
                          fields[1],
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: fields[0]),
                        const SizedBox(width: RuQiSpacing.md),
                        Expanded(child: fields[1]),
                      ],
                    );
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                DropdownButtonFormField<_TaskStatus>(
                  key: const ValueKey('task-status-field'),
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: '状态'),
                  items: [
                    for (final status in _TaskStatus.values)
                      DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _status = value);
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                TextField(
                  key: const ValueKey('task-team-field'),
                  controller: _team,
                  decoration: const InputDecoration(labelText: '关联团队'),
                ),
                const SizedBox(height: RuQiSpacing.md),
                TextField(
                  key: const ValueKey('task-project-field'),
                  controller: _project,
                  decoration: const InputDecoration(labelText: '关联项目'),
                ),
                if (!creating) ...[
                  const SizedBox(height: RuQiSpacing.lg),
                  const Divider(),
                  const SizedBox(height: RuQiSpacing.md),
                  const _SectionTitle('任务活动'),
                  const SizedBox(height: RuQiSpacing.xs),
                  _ActivityRow(
                    actor: widget.task!.creator,
                    action: '创建了任务',
                    time: widget.task!.createdAt,
                  ),
                ],
                const SizedBox(height: RuQiSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: widget.onCancel,
                      child: const Text('取消'),
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    FilledButton(
                      onPressed: _submit,
                      child: Text(creating ? '创建任务' : '保存'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskPanel extends StatelessWidget {
  const _TaskPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 980),
      child: Material(
        color: theme.brightness == Brightness.dark
            ? theme.colorScheme.surfaceContainerLow
            : theme.colorScheme.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          child: child,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _PersonCell extends StatelessWidget {
  const _PersonCell({
    required this.name,
    required this.account,
    this.compact = false,
  });

  final String name;
  final String account;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted =
        theme.extension<RuQiThemeExtension>()?.inkMuted ??
        theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: compact ? 10 : 12,
          backgroundColor: theme.colorScheme.surfaceContainerHigh,
          child: Text(
            name.characters.first,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: compact ? 9 : 11,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              if (!compact)
                Text(
                  account,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DateTimeText extends StatelessWidget {
  const _DateTimeText({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parts = value.split(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(parts.first, style: theme.textTheme.bodySmall),
        if (parts.length > 1)
          Text(
            parts.skip(1).join(' '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
      ],
    );
  }
}

class _TaskStatusBadge extends StatelessWidget {
  const _TaskStatusBadge({required this.status});

  final _TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extension = theme.extension<RuQiThemeExtension>();
    final color = switch (status) {
      _TaskStatus.pending => extension?.warning ?? const Color(0xFFD97706),
      _TaskStatus.processing => theme.colorScheme.primary,
      _TaskStatus.completed => extension?.success ?? const Color(0xFF16A34A),
      _TaskStatus.closed => theme.colorScheme.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 6, color: color),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentRow extends StatelessWidget {
  const _CommentRow({required this.comment});

  final _TaskComment comment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: RuQiSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: theme.colorScheme.surfaceContainerHigh,
            child: Text(
              comment.author.characters.first,
              style: theme.textTheme.labelSmall,
            ),
          ),
          const SizedBox(width: RuQiSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.author,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.createdAt,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(comment.content, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentComposer extends StatefulWidget {
  const _CommentComposer({required this.onSubmit});

  final ValueChanged<String> onSubmit;

  @override
  State<_CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<_CommentComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onSubmit(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const CircleAvatar(radius: 13, child: Icon(Icons.person, size: 15)),
        const SizedBox(width: RuQiSpacing.xs),
        Expanded(
          child: TextField(
            key: const ValueKey('task-comment-field'),
            controller: _controller,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(hintText: '请输入回复内容'),
          ),
        ),
        const SizedBox(width: RuQiSpacing.xs),
        IconButton(
          tooltip: '发布评论',
          onPressed: _submit,
          icon: const Icon(Icons.send_rounded, size: 18),
        ),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.actor,
    required this.action,
    required this.time,
  });

  final String actor;
  final String action;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            Icons.circle,
            size: 5,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$actor $action',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            time,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

extension on _TaskScope {
  String get label => switch (this) {
    _TaskScope.assigned => '指派给我',
    _TaskScope.created => '我创建的',
    _TaskScope.all => '全部任务',
  };

  String get description => switch (this) {
    _TaskScope.assigned => '指派给我的任务',
    _TaskScope.created => '由我创建的任务',
    _TaskScope.all => '任务',
  };
}

extension on _TaskStatus {
  String get label => switch (this) {
    _TaskStatus.pending => '待处理',
    _TaskStatus.processing => '处理中',
    _TaskStatus.completed => '已完成',
    _TaskStatus.closed => '关闭',
  };
}

const _initialComments = <int, List<_TaskComment>>{
  1: [
    _TaskComment(
      author: '陈晓',
      content: '商品名称和主图已经同步，请重点复核价格与库存。',
      createdAt: '2026-12-05 09:42',
    ),
  ],
};

const _initialTasks = <_TaskItem>[
  _TaskItem(
    id: 1,
    title: '核对加纳站点商品信息',
    description: '完成 TospinoMall 加纳站点本周商品信息核对，并将异常商品同步给店铺负责人。',
    status: _TaskStatus.processing,
    creator: '陈晓',
    creatorAccount: 'Account:chenxiao',
    assignee: '李明',
    assigneeAccount: 'Account:main',
    createdAt: '2026-12-05 09:30:00',
    statusChangedAt: '2026-12-06 11:20:00',
    dueAt: '2026-12-12 18:00',
    team: '深圳XX有限责任公司',
    project: 'TospinoMall',
  ),
  _TaskItem(
    id: 2,
    title: '补充 TospinoMall 店铺资质',
    description: '补充企业主体证明材料，并确认营业执照与店铺主体一致。',
    status: _TaskStatus.pending,
    creator: '王强',
    creatorAccount: 'Account:wangqiang',
    assignee: '李明',
    assigneeAccount: 'Account:main',
    createdAt: '2026-12-05 10:12:00',
    statusChangedAt: '2026-12-05 10:12:00',
    dueAt: '2026-12-10 12:00',
    team: '一号团队',
    project: '店铺资质',
  ),
  _TaskItem(
    id: 3,
    title: '确认苏州团队角色权限',
    description: '复核苏州团队管理员、运营和访客角色的数据权限范围。',
    status: _TaskStatus.completed,
    creator: '李明',
    creatorAccount: 'Account:main',
    assignee: '赵敏',
    assigneeAccount: 'Account:zhaomin',
    createdAt: '2026-12-04 15:08:00',
    statusChangedAt: '2026-12-06 09:40:00',
    dueAt: '2026-12-08 16:00',
    team: '苏州团队',
    project: '权限治理',
  ),
  _TaskItem(
    id: 4,
    title: '准备三月结算对账单',
    description: '汇总 TMS 商家三月账单并检查异常费用。',
    status: _TaskStatus.pending,
    creator: '李明',
    creatorAccount: 'Account:main',
    assignee: '李明',
    assigneeAccount: 'Account:main',
    createdAt: '2026-12-03 14:20:00',
    statusChangedAt: '2026-12-03 14:20:00',
    dueAt: '2026-12-09 18:00',
    team: '深圳XX有限责任公司',
    project: '财务结算',
  ),
  _TaskItem(
    id: 5,
    title: '更新加纳站点商品价格',
    description: '根据最新汇率调整加纳站点商品售价并完成抽检。',
    status: _TaskStatus.completed,
    creator: '陈晓',
    creatorAccount: 'Account:chenxiao',
    assignee: '李明',
    assigneeAccount: 'Account:main',
    createdAt: '2026-12-02 11:00:00',
    statusChangedAt: '2026-12-05 17:30:00',
    dueAt: '2026-12-06 18:00',
    team: '深圳XX有限责任公司',
    project: '商品中心',
  ),
  _TaskItem(
    id: 6,
    title: '整理供应商合同附件',
    description: '将新签署的供应商合同归档到团队文档。',
    status: _TaskStatus.closed,
    creator: '王强',
    creatorAccount: 'Account:wangqiang',
    assignee: '李明',
    assigneeAccount: 'Account:main',
    createdAt: '2026-12-01 10:18:00',
    statusChangedAt: '2026-12-03 16:15:00',
    dueAt: '2026-12-05 18:00',
    team: '一号团队',
    project: '合同管理',
  ),
  _TaskItem(
    id: 7,
    title: '复核邀请成员操作日志',
    description: '检查近期邀请成员、接受邀请与角色变更记录。',
    status: _TaskStatus.processing,
    creator: '李明',
    creatorAccount: 'Account:main',
    assignee: '吴婷',
    assigneeAccount: 'Account:wuting',
    createdAt: '2026-11-30 09:45:00',
    statusChangedAt: '2026-12-02 14:05:00',
    dueAt: '2026-12-07 18:00',
    team: '深圳XX有限责任公司',
    project: '团队设置',
  ),
  _TaskItem(
    id: 8,
    title: '补充蓝海仓储服务资质',
    description: '上传仓储服务能力说明与场地证明，用于 TosWMS 准入复核。',
    status: _TaskStatus.pending,
    creator: '平台商业运营',
    creatorAccount: 'Account:platform-operations',
    assignee: '李娜',
    assigneeAccount: 'Account:lina',
    createdAt: '2026-12-07 11:00:00',
    statusChangedAt: '2026-12-07 11:00:00',
    dueAt: '2026-12-12 18:00',
    team: '蓝海仓储团队',
    project: 'TosWMS',
    tenantName: '蓝海贸易有限公司',
  ),
  _TaskItem(
    id: 9,
    title: '确认恒信数据交付清单',
    description: '核对数据分析平台的交付范围、验收人与上线时间。',
    status: _TaskStatus.processing,
    creator: '平台商业运营',
    creatorAccount: 'Account:platform-operations',
    assignee: '赵敏',
    assigneeAccount: 'Account:zhaomin',
    createdAt: '2026-12-06 14:30:00',
    statusChangedAt: '2026-12-07 09:15:00',
    dueAt: '2026-12-11 18:00',
    team: '恒信数据团队',
    project: '数据分析平台',
    tenantName: '恒信金融服务有限公司',
  ),
];
