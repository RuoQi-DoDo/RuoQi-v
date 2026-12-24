import 'package:material_ui/material_ui.dart';

class BusinessQualificationRecord {
  const BusinessQualificationRecord({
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
  });

  final String id;
  final String companyName;
  final String registrationNumber;
  final String legalRepresentative;
  final String documentType;
  final String documentNumber;
  final String validity;
  final String status;
  final String note;
  final String submittedAt;

  String get maskedDocumentNumber {
    if (documentNumber.length <= 4) return documentNumber;
    return '•••• ${documentNumber.substring(documentNumber.length - 4)}';
  }
}

class BusinessQualificationDraft {
  const BusinessQualificationDraft({
    required this.companyName,
    required this.registrationNumber,
    required this.legalRepresentative,
    required this.documentType,
    required this.documentNumber,
    required this.validity,
  });

  final String companyName;
  final String registrationNumber;
  final String legalRepresentative;
  final String documentType;
  final String documentNumber;
  final String validity;
}

class BusinessApplicationRecord {
  const BusinessApplicationRecord({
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
    required this.status,
    required this.note,
    required this.submittedAt,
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
  final String status;
  final String note;
  final String submittedAt;
}

class BusinessApplicationDraft {
  const BusinessApplicationDraft({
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
  });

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
}

/// 业务端控制台的轻量内存状态，供资质管理、应用市场和申请记录共享。
class BusinessConsoleStore extends ChangeNotifier {
  BusinessConsoleStore()
    : qualifications = List.of(_initialQualifications),
      applications = List.of(_initialApplications);

  final List<BusinessQualificationRecord> qualifications;
  final List<BusinessApplicationRecord> applications;
  int _qualificationSequence = 3;
  int _applicationSequence = 4;

  List<BusinessQualificationRecord> get approvedQualifications {
    return qualifications
        .where((record) => record.status == '审核通过')
        .toList(growable: false);
  }

  BusinessQualificationRecord submitQualification(
    BusinessQualificationDraft draft,
  ) {
    _qualificationSequence++;
    final record = BusinessQualificationRecord(
      id:
          'Q-${DateTime.now().year}-'
          '${_qualificationSequence.toString().padLeft(4, '0')}',
      companyName: draft.companyName,
      registrationNumber: draft.registrationNumber,
      legalRepresentative: draft.legalRepresentative,
      documentType: draft.documentType,
      documentNumber: draft.documentNumber,
      validity: draft.validity,
      status: '审核中',
      note: '企业主体与法人证件已提交，等待平台审核',
      submittedAt: '刚刚',
    );
    qualifications.insert(0, record);
    notifyListeners();
    return record;
  }

  BusinessApplicationRecord submitApplication(BusinessApplicationDraft draft) {
    _applicationSequence++;
    final record = BusinessApplicationRecord(
      id:
          'APP-${DateTime.now().year}-'
          '${_applicationSequence.toString().padLeft(4, '0')}',
      appId: draft.appId,
      appName: draft.appName,
      entryName: draft.entryName,
      cooperationIdentity: draft.cooperationIdentity,
      companyName: draft.companyName,
      registrationNumber: draft.registrationNumber,
      contactName: draft.contactName,
      contactEmail: draft.contactEmail,
      contactPhone: draft.contactPhone,
      appFields: Map.unmodifiable(draft.appFields),
      status: '待审核',
      note: '企业资料、业务联系人与应用申请信息已提交',
      submittedAt: '刚刚',
    );
    applications.insert(0, record);
    notifyListeners();
    return record;
  }
}

const _initialQualifications = <BusinessQualificationRecord>[
  BusinessQualificationRecord(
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
  ),
  BusinessQualificationRecord(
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
  ),
  BusinessQualificationRecord(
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
  ),
];

const _initialApplications = <BusinessApplicationRecord>[
  BusinessApplicationRecord(
    id: 'APP-2026-0001',
    appId: 'toserp',
    appName: 'TosERP',
    entryName: 'tos-erp-growth-partner',
    cooperationIdentity: '商家',
    companyName: 'Growth Partner Ltd.',
    registrationNumber: 'GP-2026-0088',
    contactName: 'Alex Mensah',
    contactEmail: 'alex@partner.com',
    contactPhone: '+233 20 000 0000',
    appFields: {'日均订单': '800 单', '对接系统': 'TosERP'},
    status: '待审核',
    note: '企业资料、业务联系人与应用申请信息已提交',
    submittedAt: '2026-03-04 09:26',
  ),
  BusinessApplicationRecord(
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
    status: '材料待补充',
    note: '需补充仓储服务能力证明',
    submittedAt: '2026-03-03 16:18',
  ),
  BusinessApplicationRecord(
    id: 'APP-2026-0003',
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
    status: '审核通过',
    note: '企业资质与应用准入审核通过',
    submittedAt: '2026-02-28 16:11',
  ),
  BusinessApplicationRecord(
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
    status: '审核未通过',
    note: '关联企业资质未通过，请先完善资质信息',
    submittedAt: '2026-02-26 14:05',
  ),
];
