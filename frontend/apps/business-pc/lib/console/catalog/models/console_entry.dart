// 控制台应用目录的统一入口模型。
import 'package:material_ui/material_ui.dart';

enum ConsoleEntryTone { neutral, success, warning, error }

class ConsoleEntryStatus {
  const ConsoleEntryStatus({required this.label, required this.tone});

  final String label;
  final ConsoleEntryTone tone;
}

class ConsoleEntryNotice {
  const ConsoleEntryNotice({
    required this.icon,
    required this.message,
    required this.tone,
  });

  final IconData icon;
  final String message;
  final ConsoleEntryTone tone;
}

sealed class ConsoleEntry {
  const ConsoleEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.tag,
    required this.status,
    required this.role,
    required this.notice,
    this.ownerLabel = 'L',
    this.menuItems = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String tag;
  final ConsoleEntryStatus status;
  final String role;
  final ConsoleEntryNotice notice;
  final String ownerLabel;
  final List<String> menuItems;

  bool get locked => false;
}

final class ConsoleAppEntry extends ConsoleEntry {
  const ConsoleAppEntry({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.icon,
    required super.accent,
    required super.tag,
    required super.status,
    required super.role,
    required super.notice,
    required this.dialogTitle,
    required this.builder,
    super.ownerLabel,
    super.menuItems,
  });

  final String dialogTitle;
  final Widget Function() builder;

  ConsoleAppEntry copyWith({
    String? title,
    String? subtitle,
    ConsoleEntryNotice? notice,
  }) {
    return ConsoleAppEntry(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon,
      accent: accent,
      tag: tag,
      status: status,
      role: role,
      notice: notice ?? this.notice,
      ownerLabel: ownerLabel,
      menuItems: menuItems,
      dialogTitle: dialogTitle,
      builder: builder,
    );
  }
}

final class ProjectEntry extends ConsoleEntry {
  const ProjectEntry({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.icon,
    required super.accent,
    required super.tag,
    required super.status,
    required super.role,
    required super.notice,
    required this.workspace,
    required this.environment,
    required this.edition,
    required this.authorized,
    this.locked = false,
    super.ownerLabel,
    super.menuItems,
  });

  final String workspace;
  final String environment;
  final String edition;
  final bool authorized;

  @override
  final bool locked;

  ProjectEntry copyWith({
    String? title,
    String? subtitle,
    ConsoleEntryNotice? notice,
    bool? locked,
  }) {
    return ProjectEntry(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon,
      accent: accent,
      tag: tag,
      status: status,
      role: role,
      notice: notice ?? this.notice,
      ownerLabel: ownerLabel,
      menuItems: menuItems,
      workspace: workspace,
      environment: environment,
      edition: edition,
      authorized: authorized,
      locked: locked ?? this.locked,
    );
  }
}
