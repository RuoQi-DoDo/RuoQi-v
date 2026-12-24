import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

class ReviewAppDefinition {
  const ReviewAppDefinition({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
}

const reviewAppDefinitions = <ReviewAppDefinition>[
  ReviewAppDefinition(
    id: 'tospinomall',
    name: 'TospinoMall',
    icon: Icons.storefront_rounded,
    color: Color(0xFFDB2777),
  ),
  ReviewAppDefinition(
    id: 'toswms',
    name: 'TosWMS',
    icon: Icons.warehouse_outlined,
    color: Color(0xFFEA580C),
  ),
  ReviewAppDefinition(
    id: 'toserp',
    name: 'TosERP',
    icon: Icons.inventory_2_outlined,
    color: Color(0xFF4F46E5),
  ),
  ReviewAppDefinition(
    id: 'tos-express',
    name: 'Tos 快递',
    icon: Icons.local_shipping_outlined,
    color: Color(0xFFD97706),
  ),
];

typedef QualificationReviewRecord = CustomerQualification;

class AppReviewRecord {
  AppReviewRecord({
    required this.id,
    required this.appId,
    required this.appName,
    required this.entryName,
    required this.cooperationIdentity,
    required this.companyName,
    required this.registrationNumber,
    required this.contactName,
    required this.contactEmail,
    required this.contactPhone,
    required this.appFields,
    required this.qualificationStatus,
    required this.status,
    required this.note,
    required this.submittedAt,
    this.reviewNote,
  });

  final String id;
  final String appId;
  final String appName;
  final String entryName;
  final String cooperationIdentity;
  final String companyName;
  final String registrationNumber;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final Map<String, String> appFields;
  final String note;
  final String submittedAt;
  String qualificationStatus;
  String status;
  String? reviewNote;
}

/// 平台端审核中心的内存状态，资质审核和订阅审核共享。
class PlatformReviewStore extends ChangeNotifier {
  PlatformReviewStore({
    QualificationStore? qualificationStore,
    ConsoleActivityStore? activityStore,
  }) : qualificationStore = qualificationStore ?? QualificationStore.shared,
       activityStore = activityStore ?? ConsoleActivityStore.shared,
       applications = List.of(_initialApplications) {
    this.qualificationStore.addListener(_qualificationsChanged);
    _syncApplicationQualifications();
  }

  final QualificationStore qualificationStore;
  final ConsoleActivityStore activityStore;
  final List<AppReviewRecord> applications;

  List<QualificationReviewRecord> get qualifications {
    return qualificationStore.qualifications;
  }

  int get pendingQualificationCount =>
      qualifications.where((record) => record.status == '审核中').length;

  int get supplementQualificationCount =>
      qualifications.where((record) => record.status == '材料待补充').length;

  int get approvedQualificationCount =>
      qualifications.where((record) => record.status == '审核通过').length;

  int get pendingApplicationCount => applications
      .where(
        (record) =>
            record.status == '待资料审核' ||
            record.status == '材料待补充' ||
            record.status == '待准入审核',
      )
      .length;

  int get approvedApplicationCount =>
      applications.where((record) => record.status == '审核通过').length;

  void _qualificationsChanged() {
    _syncApplicationQualifications();
    notifyListeners();
  }

  @override
  void dispose() {
    qualificationStore.removeListener(_qualificationsChanged);
    super.dispose();
  }

  void approveQualification(String id) {
    final record = _qualification(id);
    _syncQualificationStatus(record.companyName, '审核通过');
    qualificationStore.updateStatus(id, '审核通过', note: '企业主体、法人证件和资质材料核验通过');
  }

  void requestQualificationSupplement(String id, {String? note}) {
    final record = _qualification(id);
    final reviewNote = _normalizeNote(note, '请补充并澄清企业资质材料');
    _syncQualificationStatus(record.companyName, '材料待补充');
    qualificationStore.updateStatus(id, '材料待补充', note: reviewNote);
  }

  void rejectQualification(String id, {String? note}) {
    final record = _qualification(id);
    final reviewNote = _normalizeNote(note, '企业主体与提交材料不一致');
    _syncQualificationStatus(record.companyName, '审核未通过');
    qualificationStore.updateStatus(id, '审核未通过', note: reviewNote);
  }

  void approveApplicationMaterials(String id) {
    final record = _application(id);
    record.status = '待准入审核';
    record.qualificationStatus = '审核通过';
    record.reviewNote = '企业资料与业务联系人审核通过，等待业务准入确认';
    var qualificationUpdated = false;
    for (final qualification in qualificationStore.qualificationsForCompany(
      record.companyName,
    )) {
      if (qualification.status != '审核通过') {
        qualificationStore.updateStatus(
          qualification.id,
          '审核通过',
          note: '由订阅审核生成并确认通过',
        );
        qualificationUpdated = true;
      }
    }
    activityStore.record(
      icon: Icons.fact_check_outlined,
      title: '${record.appName} 资料审核通过',
      description: '${record.companyName} · ${record.entryName}',
      tenantName: record.companyName,
    );
    if (!qualificationUpdated) notifyListeners();
  }

  void approveApplicationAdmission(String id) {
    final record = _application(id);
    record.status = '审核通过';
    record.qualificationStatus = '审核通过';
    record.reviewNote = '企业资质、合作身份与应用业务能力均符合准入要求';
    activityStore.record(
      icon: Icons.verified_outlined,
      title: '${record.appName} 订阅审核通过',
      description: '${record.companyName} · ${record.entryName}',
      tenantName: record.companyName,
    );
    notifyListeners();
  }

  void requestApplicationSupplement(String id, {String? note}) {
    final record = _application(id);
    record.status = '材料待补充';
    record.reviewNote = _normalizeNote(note, '请补充订阅审核所需材料');
    activityStore.record(
      icon: Icons.fact_check_outlined,
      title: '${record.appName} 订阅材料待补充',
      description: '${record.companyName} · ${record.reviewNote}',
      tenantName: record.companyName,
    );
    notifyListeners();
  }

  void rejectApplication(String id, {String? note}) {
    final record = _application(id);
    record.status = '审核未通过';
    record.reviewNote = _normalizeNote(note, '当前申请不符合应用准入要求');
    activityStore.record(
      icon: Icons.block_outlined,
      title: '${record.appName} 订阅审核未通过',
      description: '${record.companyName} · ${record.reviewNote}',
      tenantName: record.companyName,
    );
    notifyListeners();
  }

  QualificationReviewRecord _qualification(String id) {
    return qualifications.firstWhere((record) => record.id == id);
  }

  AppReviewRecord _application(String id) {
    return applications.firstWhere((record) => record.id == id);
  }

  void _syncQualificationStatus(String companyName, String status) {
    for (final application in applications) {
      if (application.companyName == companyName) {
        application.qualificationStatus = status;
      }
    }
  }

  void _syncApplicationQualifications() {
    for (final application in applications) {
      final matches = qualificationStore.qualificationsForCompany(
        application.companyName,
      );
      if (matches.isNotEmpty) {
        application.qualificationStatus = matches.first.status;
      }
    }
  }

  String _normalizeNote(String? note, String fallback) {
    final value = note?.trim() ?? '';
    return value.isEmpty ? fallback : value;
  }
}

final _initialApplications = <AppReviewRecord>[
  AppReviewRecord(
    id: 'APP-2026-0001',
    appId: 'tospinomall',
    appName: 'TospinoMall',
    entryName: 'growth-partner-mall',
    cooperationIdentity: '商家',
    companyName: 'Growth Partner Ltd.',
    registrationNumber: 'GP-2026-0088',
    contactName: 'Alex Mensah',
    contactEmail: 'alex@partner.com',
    contactPhone: '+233 20 000 0000',
    appFields: {'合作站点': 'Ghana', '主营类目': '家居 / 日用百货'},
    qualificationStatus: '审核通过',
    status: '待资料审核',
    note: '企业资料、业务联系人与应用申请信息已提交',
    submittedAt: '2026-03-04 09:26',
  ),
  AppReviewRecord(
    id: 'APP-2026-0002',
    appId: 'toswms',
    appName: 'TosWMS',
    entryName: 'accra-growth-wms',
    cooperationIdentity: '服务商',
    companyName: 'Accra Growth Partner Ltd.',
    registrationNumber: 'GH-ACC-2026-019',
    contactName: 'Akosua Boateng',
    contactEmail: 'akosua@accragrowth.example',
    contactPhone: '+233 24 880 1200',
    appFields: {'仓储面积': '1,200㎡', '服务区域': 'Accra'},
    qualificationStatus: '审核中',
    status: '材料待补充',
    note: '需补充仓储服务能力证明',
    submittedAt: '2026-03-03 16:18',
    reviewNote: '请补充仓储服务能力证明',
  ),
  AppReviewRecord(
    id: 'APP-2026-0003',
    appId: 'toserp',
    appName: 'TosERP',
    entryName: 'nova-tech-erp',
    cooperationIdentity: '商家',
    companyName: 'Nova Tech Ltd.',
    registrationNumber: 'GH-NOV-2026-031',
    contactName: 'Ama Owusu',
    contactEmail: 'ama@novatech.example',
    contactPhone: '+233 55 120 8800',
    appFields: {'日均订单': '800 单', '对接系统': 'TosERP'},
    qualificationStatus: '审核通过',
    status: '待准入审核',
    note: '企业资料与联系人已通过审核',
    submittedAt: '2026-03-01 15:40',
    reviewNote: '企业资料与业务联系人审核通过，等待业务准入确认',
  ),
  AppReviewRecord(
    id: 'APP-2026-0004',
    appId: 'tos-express',
    appName: 'Tos 快递',
    entryName: 'tema-express',
    cooperationIdentity: '合作伙伴',
    companyName: 'Tema Partner Ltd.',
    registrationNumber: 'GH-TEM-2026-012',
    contactName: 'Yaw Mensah',
    contactEmail: 'yaw@temapartner.example',
    contactPhone: '+233 24 355 1122',
    appFields: {'配送区域': 'Greater Accra', '日均单量': '300 单'},
    qualificationStatus: '审核未通过',
    status: '待资料审核',
    note: '关联企业资质尚未通过',
    submittedAt: '2026-02-26 14:05',
  ),
  AppReviewRecord(
    id: 'APP-2026-0005',
    appId: 'tospinomall',
    appName: 'TospinoMall',
    entryName: 'lagos-commerce-mall',
    cooperationIdentity: '服务商',
    companyName: 'Lagos Commerce Partner Ltd.',
    registrationNumber: 'NG-LAG-2026-007',
    contactName: 'Chinedu Okafor',
    contactEmail: 'chinedu@lagoscommerce.example',
    contactPhone: '+234 80 100 2211',
    appFields: {'合作站点': 'Nigeria', '主营类目': '消费电子 / 家居'},
    qualificationStatus: '审核通过',
    status: '审核通过',
    note: '企业资质与应用准入审核通过',
    submittedAt: '2026-02-25 09:12',
    reviewNote: '企业资质、合作身份与应用业务能力均符合准入要求',
  ),
];
