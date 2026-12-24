import 'package:material_ui/material_ui.dart';

import 'activity_feed.dart';

/// 客户企业资质记录。平台审核与业务端资质管理共用同一模型。
class CustomerQualification {
  CustomerQualification({
    required this.id,
    required this.companyName,
    required this.registrationNumber,
    required this.legalRepresentative,
    required this.documentType,
    required this.documentNumber,
    required this.validity,
    required this.status,
    required this.note,
    required this.submittedAt,
    required this.customerName,
    this.reviewNote,
  });

  final String id;
  final String companyName;
  final String registrationNumber;
  final String legalRepresentative;
  final String documentType;
  final String documentNumber;
  final String validity;
  String status;
  final String note;
  final String submittedAt;
  String customerName;
  String? reviewNote;

  String get maskedDocumentNumber {
    if (documentNumber.length <= 4) return documentNumber;
    return '•••• ${documentNumber.substring(documentNumber.length - 4)}';
  }
}

/// 客户应用与资质记录的绑定关系。
class QualificationApplicationLink {
  QualificationApplicationLink({
    required this.appId,
    required this.appName,
    required this.customerName,
    this.qualificationId,
    this.status = '运行中',
  });

  final String appId;
  String appName;
  String customerName;
  String? qualificationId;
  String status;
}

/// 企业资质与客户应用的共享状态。
///
/// 对应关系：业务端「资质管理」↔ 商业运营「资质列表 / 资质审核」。
/// 审核状态、关联客户应用和操作动态必须通过此 Store 联动。
class QualificationStore extends ChangeNotifier {
  QualificationStore({
    List<CustomerQualification>? initialQualifications,
    List<QualificationApplicationLink>? initialLinks,
    ConsoleActivityStore? activityStore,
  }) : qualifications = List.of(
         initialQualifications ?? initialCustomerQualifications,
       ),
       applicationLinks = List.of(
         initialLinks ?? initialQualificationApplicationLinks,
       ),
       activityStore = activityStore ?? ConsoleActivityStore.shared;

  static final QualificationStore shared = QualificationStore();

  final List<CustomerQualification> qualifications;
  final List<QualificationApplicationLink> applicationLinks;
  final ConsoleActivityStore activityStore;
  int _sequence = 100;

  CustomerQualification? qualificationById(String? id) {
    if (id == null) return null;
    for (final record in qualifications) {
      if (record.id == id) return record;
    }
    return null;
  }

  CustomerQualification? qualificationForCustomer(String customerName) {
    for (final record in qualifications) {
      if (record.customerName == customerName) return record;
    }
    return null;
  }

  QualificationApplicationLink? linkForApplication(String appId) {
    for (final link in applicationLinks) {
      if (link.appId == appId) return link;
    }
    return null;
  }

  CustomerQualification? qualificationForApplication(String appId) {
    return qualificationById(linkForApplication(appId)?.qualificationId);
  }

  List<QualificationApplicationLink> linksForQualification(String id) {
    return applicationLinks
        .where((link) => link.qualificationId == id)
        .toList(growable: false);
  }

  List<CustomerQualification> qualificationsForCompany(String companyName) {
    return qualifications
        .where((record) => record.companyName == companyName)
        .toList(growable: false);
  }

  CustomerQualification submit({
    required String companyName,
    required String registrationNumber,
    required String legalRepresentative,
    required String documentType,
    required String documentNumber,
    required String validity,
    required String customerName,
  }) {
    _sequence++;
    final record = CustomerQualification(
      id: 'Q-${DateTime.now().year}-${_sequence.toString().padLeft(4, '0')}',
      companyName: companyName,
      registrationNumber: registrationNumber,
      legalRepresentative: legalRepresentative,
      documentType: documentType,
      documentNumber: documentNumber,
      validity: validity,
      status: '审核中',
      note: '企业主体与法人证件已提交，等待平台审核',
      submittedAt: '刚刚',
      customerName: customerName,
    );
    qualifications.insert(0, record);
    activityStore.record(
      icon: Icons.verified_user_outlined,
      title: '提交企业资质审核',
      description: '$companyName · $registrationNumber',
      tenantName: customerName,
    );
    notifyListeners();
    return record;
  }

  void linkApplication({
    required String appId,
    required String appName,
    required String customerName,
    String? qualificationId,
    String status = '运行中',
  }) {
    final existing = linkForApplication(appId);
    if (existing != null) {
      existing.appName = appName;
      existing.customerName = customerName;
      existing.qualificationId = qualificationId;
      existing.status = status;
    } else {
      applicationLinks.add(
        QualificationApplicationLink(
          appId: appId,
          appName: appName,
          customerName: customerName,
          qualificationId: qualificationId,
          status: status,
        ),
      );
    }
    activityStore.record(
      icon: Icons.apps_outlined,
      title: existing == null ? '关联客户应用「$appName」' : '更新客户应用「$appName」',
      description: '$customerName · $status',
      tenantName: customerName,
    );
    notifyListeners();
  }

  void renameApplication(String appId, String name) {
    final link = linkForApplication(appId);
    if (link == null || link.appName == name) return;
    final previousName = link.appName;
    link.appName = name;
    activityStore.record(
      icon: Icons.edit_outlined,
      title: '客户应用已更名',
      description: '$previousName → $name',
      tenantName: link.customerName,
    );
    notifyListeners();
  }

  void updateApplicationStatus(String appId, String status) {
    final link = linkForApplication(appId);
    if (link == null || link.status == status) return;
    link.status = status;
    activityStore.record(
      icon: Icons.sync_rounded,
      title: '客户应用状态已更新',
      description: '${link.appName} · $status',
      tenantName: link.customerName,
    );
    notifyListeners();
  }

  void unlinkApplication(String appId) {
    final link = linkForApplication(appId);
    if (link == null) return;
    applicationLinks.removeWhere((item) => item.appId == appId);
    activityStore.record(
      icon: Icons.delete_outline_rounded,
      title: '删除客户应用「${link.appName}」',
      description: link.customerName,
      tenantName: link.customerName,
    );
    notifyListeners();
  }

  void updateStatus(String id, String status, {String? note}) {
    final record = qualificationById(id);
    if (record == null) return;
    record.status = status;
    record.reviewNote = note?.trim();
    activityStore.record(
      icon: Icons.fact_check_outlined,
      title: '资质审核状态更新',
      description: '${record.companyName} · $status',
      tenantName: record.customerName,
    );
    notifyListeners();
  }

  void renameCustomer(String previousName, String nextName) {
    final next = nextName.trim();
    if (next.isEmpty || previousName == next) return;
    var changed = false;
    for (final record in qualifications) {
      if (record.customerName == previousName) {
        record.customerName = next;
        changed = true;
      }
    }
    for (final link in applicationLinks) {
      if (link.customerName == previousName) {
        link.customerName = next;
        changed = true;
      }
    }
    if (!changed) return;
    activityStore.record(
      icon: Icons.domain_outlined,
      title: '客户名称已更新',
      description: '$previousName → $next',
      tenantName: next,
    );
    notifyListeners();
  }
}

final initialCustomerQualifications = <CustomerQualification>[
  CustomerQualification(
    id: 'Q-2026-0001',
    companyName: 'Growth Partner Ltd.',
    registrationNumber: 'GP-2026-0088',
    legalRepresentative: 'Kwame Mensah',
    documentType: 'Ghana Card',
    documentNumber: 'GHA-48211973',
    validity: '2024-03-18 至 2034-03-17',
    status: '审核通过',
    note: '营业执照、联系人、税务及收款账户资料完整',
    submittedAt: '2026-03-04 09:26',
    customerName: '星云科技有限公司',
    reviewNote: '企业主体、法人证件和资质材料核验通过',
  ),
  CustomerQualification(
    id: 'Q-2026-0002',
    companyName: 'Accra Growth Partner Ltd.',
    registrationNumber: 'GH-ACC-2026-019',
    legalRepresentative: 'Akosua Boateng',
    documentType: '护照',
    documentNumber: 'G12345678',
    validity: '2025-08-01 至 2030-07-31',
    status: '审核中',
    note: '新增主体资质正在等待平台审核',
    submittedAt: '2026-03-03 16:18',
    customerName: '蓝海贸易有限公司',
  ),
  CustomerQualification(
    id: 'Q-2026-0003',
    companyName: 'Tema Partner Ltd.',
    registrationNumber: 'GH-TEM-2026-012',
    legalRepresentative: 'Yaw Mensah',
    documentType: 'Ghana Card',
    documentNumber: 'GHA-90881234',
    validity: '2023-06-12 至 2033-06-11',
    status: '审核未通过',
    note: '注册地址与法人证件信息不一致，请修改后重新提交',
    submittedAt: '2026-03-01 11:42',
    customerName: '星云科技有限公司',
  ),
  CustomerQualification(
    id: 'Q-2026-0004',
    companyName: 'Lagos Commerce Partner Ltd.',
    registrationNumber: 'NG-LAG-2026-007',
    legalRepresentative: 'Chinedu Okafor',
    documentType: '护照',
    documentNumber: 'A09876543',
    validity: '2024-11-02 至 2029-11-01',
    status: '材料待补充',
    note: '企业注册证明清晰，但服务能力说明待补充',
    submittedAt: '2026-03-02 14:05',
    customerName: '晨曦教育科技有限公司',
    reviewNote: '请补充仓储与配送服务能力说明',
  ),
  CustomerQualification(
    id: 'Q-2026-0005',
    companyName: 'Nova Tech Ltd.',
    registrationNumber: 'GH-NOV-2026-031',
    legalRepresentative: 'Ama Owusu',
    documentType: 'Ghana Card',
    documentNumber: 'GHA-66778899',
    validity: '2025-01-10 至 2035-01-09',
    status: '审核通过',
    note: '企业主体、服务能力与税务资料完整',
    submittedAt: '2026-02-28 10:08',
    customerName: '恒信金融服务有限公司',
    reviewNote: '企业主体、法人证件和资质材料核验通过',
  ),
];

final initialQualificationApplicationLinks = <QualificationApplicationLink>[
  QualificationApplicationLink(
    appId: 'APP-0001',
    appName: '官网门户',
    customerName: '星云科技有限公司',
    qualificationId: 'Q-2026-0001',
  ),
  QualificationApplicationLink(
    appId: 'APP-0002',
    appName: '商城小程序',
    customerName: '蓝海贸易有限公司',
    qualificationId: 'Q-2026-0002',
  ),
  QualificationApplicationLink(
    appId: 'APP-0003',
    appName: '内部 OA 系统',
    customerName: '星云科技有限公司',
    qualificationId: 'Q-2026-0003',
  ),
  QualificationApplicationLink(
    appId: 'APP-0004',
    appName: '数据分析平台',
    customerName: '恒信金融服务有限公司',
    qualificationId: 'Q-2026-0005',
  ),
];
