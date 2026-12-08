// 团队原型数据。
import 'package:material_ui/material_ui.dart';

import '../models/team_models.dart';

const initialTeams = <TeamItem>[
  TeamItem(
    name: '深圳XX有限责任公司',
    id: 'vugtueanfc',
    organization: '一号团队',
    applications: 2,
    projects: 10,
    lastAccess: '2 小时前',
    role: '所有者',
    accent: Color(0xFFDB2777),
  ),
  TeamItem(
    name: '一号团队',
    id: 'dfgsddds',
    organization: '深圳XX有限责任公司',
    applications: 3,
    projects: 10,
    lastAccess: '2 小时前',
    role: '管理员',
    accent: Color(0xFF4F46E5),
  ),
  TeamItem(
    name: '柳州团队',
    id: 'w2efsfsaa',
    organization: '柳州运营中心',
    applications: 4,
    projects: 2,
    lastAccess: '4 小时前',
    role: '管理员',
    accent: Color(0xFF9333EA),
  ),
  TeamItem(
    name: '苏州团队',
    id: 'gyertywr5te',
    organization: '苏州运营中心',
    applications: 5,
    projects: 1,
    lastAccess: '5 天前',
    role: '普通成员',
    accent: Color(0xFF0D9488),
  ),
  TeamItem(
    name: '南京团队',
    id: 'gfhfdghff',
    organization: '南京运营中心',
    applications: 7,
    projects: 2,
    lastAccess: '从未',
    role: '普通成员',
    accent: Color(0xFF64748B),
  ),
  TeamItem(
    name: '天津团队',
    id: 'werwewg',
    organization: '天津运营中心',
    applications: 8,
    projects: 1,
    lastAccess: '从未',
    role: '访客',
    accent: Color(0xFFEA580C),
  ),
];

const teamApplications = <(String, String, String, String, String)>[
  ('陈晓', '个人加入', '负责跨境店铺运营，申请加入项目协作。', '2025-03-04 09:26', '待审核'),
  ('苏州星河贸易', '团队加入', '申请以供应商身份加入 TospinoMall。', '2025-03-03 16:18', '待审核'),
];

const initialRoles = <TeamRole>[
  TeamRole('所有者', 1, '团队全部权限'),
  TeamRole('管理员', 3, '除解散团队外的管理权限'),
  TeamRole('项目管理员', 6, '管理指定项目'),
  TeamRole('普通成员', 12, '访问参与的团队项目'),
  TeamRole('访客', 4, '只读访问授权范围'),
];

const initialMembers = <TeamMember>[
  TeamMember(
    name: '李明',
    email: 'liming@example.com',
    role: '所有者',
    status: '活跃',
    projectCount: 10,
  ),
  TeamMember(
    name: '陈晓',
    email: 'chenxiao@example.com',
    role: '管理员',
    status: '活跃',
    projectCount: 8,
  ),
  TeamMember(
    name: '王强',
    email: 'wangqiang@example.com',
    role: '项目管理员',
    status: '活跃',
    projectCount: 4,
  ),
  TeamMember(
    name: '赵敏',
    email: 'zhaomin@example.com',
    role: '普通成员',
    status: '等待接受',
    projectCount: 0,
  ),
];
