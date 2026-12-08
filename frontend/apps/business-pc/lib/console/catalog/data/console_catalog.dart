// 工作台应用目录原型数据。
import 'package:material_ui/material_ui.dart';

import '../../../tms_merchant/marketing_page.dart';
import '../../../tos_advertiser/home_page.dart';
import '../../../tos_store/home_page.dart';
import '../models/console_entry.dart';

const _businessAccent = Color(0xFF9333EA);
const _appMenuItems = ['应用设置', '访问权限', '查看详情'];
const _projectMenuItems = ['项目设置', '团队成员', '订阅与计费'];

const teamManagementLabel = '团队管理';

const businessConsoleApps = <ConsoleAppEntry>[
  ConsoleAppEntry(
    id: 'tms-merchant',
    title: 'TMS商家',
    subtitle: '商家端',
    icon: Icons.storefront_outlined,
    accent: _businessAccent,
    tag: '商家域',
    status: ConsoleEntryStatus(label: '活跃', tone: ConsoleEntryTone.success),
    role: '所有者',
    notice: ConsoleEntryNotice(
      icon: Icons.workspace_premium_outlined,
      message: '首屏 · 功能 · 对比 · 定价 · 收尾 CTA',
      tone: ConsoleEntryTone.warning,
    ),
    menuItems: _appMenuItems,
    dialogTitle: 'TMS商家 PC — 营销落地页',
    builder: _tmsMerchantApp,
  ),
  ConsoleAppEntry(
    id: 'tos-advertiser',
    title: 'TOS广告主',
    subtitle: 'IDM 租户业务',
    icon: Icons.fingerprint,
    accent: _businessAccent,
    tag: '广告主域',
    status: ConsoleEntryStatus(label: '活跃', tone: ConsoleEntryTone.success),
    role: '所有者',
    notice: ConsoleEntryNotice(
      icon: Icons.workspace_premium_outlined,
      message: '自建应用 · 身份源 · 导入 · 消息设置',
      tone: ConsoleEntryTone.warning,
    ),
    menuItems: _appMenuItems,
    dialogTitle: 'TOS广告主 PC — IDM 租户业务',
    builder: _tosAdvertiserApp,
  ),
  ConsoleAppEntry(
    id: 'tos-store',
    title: 'TOS店铺',
    subtitle: '店铺中心',
    icon: Icons.handshake_outlined,
    accent: _businessAccent,
    tag: '店铺域',
    status: ConsoleEntryStatus(label: '活跃', tone: ConsoleEntryTone.success),
    role: '所有者',
    notice: ConsoleEntryNotice(
      icon: Icons.workspace_premium_outlined,
      message: '店铺概览（原型占位）',
      tone: ConsoleEntryTone.warning,
    ),
    menuItems: _appMenuItems,
    dialogTitle: 'TOS店铺 PC — 店铺中心',
    builder: _tosStoreApp,
  ),
];

const initialProjectEntries = <ProjectEntry>[
  ProjectEntry(
    id: 'amie-mall',
    title: 'AmieMall',
    subtitle: 'TospinoMall · 加纳 · 商家端',
    icon: Icons.storefront_rounded,
    accent: Color(0xFF0D9488),
    tag: 'B2C · 免费版',
    status: ConsoleEntryStatus(label: '活跃', tone: ConsoleEntryTone.success),
    role: '所有者',
    notice: ConsoleEntryNotice(
      icon: Icons.workspace_premium_outlined,
      message: '您当前的订阅服务到期，续费后可恢复',
      tone: ConsoleEntryTone.warning,
    ),
    menuItems: _projectMenuItems,
    workspace: 'TospinoMall · 加纳',
    environment: '商家端',
    edition: 'B2C · 免费版',
    authorized: true,
  ),
  ProjectEntry(
    id: 'wms',
    title: 'WMS 货主端',
    subtitle: 'TosWMS · 英国 · 运营端',
    icon: Icons.inventory_2_outlined,
    accent: Color(0xFFEA580C),
    tag: 'B2B · 专业版',
    status: ConsoleEntryStatus(label: '活跃', tone: ConsoleEntryTone.error),
    role: '成员',
    notice: ConsoleEntryNotice(
      icon: Icons.error_outline_rounded,
      message: '您当前的订阅服务到期，续费后可恢复',
      tone: ConsoleEntryTone.error,
    ),
    menuItems: _projectMenuItems,
    workspace: 'TosWMS · 英国',
    environment: '运营端',
    edition: 'B2B · 专业版',
    authorized: true,
    locked: true,
  ),
  ProjectEntry(
    id: 'tos-erp',
    title: 'TosERP',
    subtitle: 'TosERP · 商家 · 商家端',
    icon: Icons.business_center_outlined,
    accent: Color(0xFF4F46E5),
    tag: 'B2E · 企业版',
    status: ConsoleEntryStatus(label: '活跃', tone: ConsoleEntryTone.error),
    role: '所有者',
    notice: ConsoleEntryNotice(
      icon: Icons.error_outline_rounded,
      message: '平台已暂停该项目的登录服务',
      tone: ConsoleEntryTone.error,
    ),
    menuItems: _projectMenuItems,
    workspace: 'TosERP · 商家',
    environment: '商家端',
    edition: 'B2E · 企业版',
    authorized: true,
    locked: true,
  ),
];

Widget _tmsMerchantApp() => const TmsMerchantMarketingPage(embedded: true);
Widget _tosAdvertiserApp() => const TosAdvertiserHomePage(embedded: true);
Widget _tosStoreApp() => const TosStoreHomePage(embedded: true);
