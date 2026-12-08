// 团队成员、角色及表单结果模型。
import 'package:material_ui/material_ui.dart';

class NewTeamValue {
  const NewTeamValue({required this.name});

  final String name;
}

class InviteMemberValue {
  const InviteMemberValue({required this.email, required this.role});

  final String email;
  final String role;
}

class TeamItem {
  const TeamItem({
    required this.name,
    required this.id,
    required this.organization,
    required this.applications,
    required this.projects,
    required this.lastAccess,
    required this.role,
    required this.accent,
  });

  final String name;
  final String id;
  final String organization;
  final int applications;
  final int projects;
  final String lastAccess;
  final String role;
  final Color accent;
}

class TeamRole {
  const TeamRole(this.name, this.members, this.description);

  final String name;
  final int members;
  final String description;

  String get code => switch (name) {
    '管理员' => 'Admin',
    '项目管理员' => 'ProjectAdmin',
    '普通成员' => 'Member',
    _ => 'CustomRole',
  };
}

class TeamMember {
  const TeamMember({
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.projectCount,
  });

  final String name;
  final String email;
  final String role;
  final String status;
  final int projectCount;
}
