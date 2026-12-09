/// 地区 & 国家。
class RegionCountry {
  const RegionCountry({
    required this.zhName,
    required this.code2,
    required this.code3,
    required this.codeNum,
    required this.dialCode,
    required this.continent,
    this.localCode = '--',
    this.enabled = true,
    this.localName = '--',
    this.phoneArea = '--',
    this.postalCode = '--',
    this.domain = '--',
    this.translationCount = 0,
    this.lastEditor = 'account001',
    this.updatedAt = '3/29/2022 10:04:32',
    this.creator = 'system',
    this.createdAt = '3/29/2022 10:04:32',
  });

  final String zhName;
  final String code2;
  final String code3;
  final String codeNum;
  final String dialCode;
  final String continent;
  final String localCode;
  final bool enabled;
  final String localName;
  final String phoneArea;
  final String postalCode;
  final String domain;
  final int translationCount;
  final String lastEditor;
  final String updatedAt;
  final String creator;
  final String createdAt;

  RegionCountry copyWith({
    String? zhName,
    String? code2,
    String? code3,
    String? codeNum,
    String? dialCode,
    String? continent,
    String? localCode,
    bool? enabled,
    String? localName,
    String? phoneArea,
    String? postalCode,
    String? domain,
    int? translationCount,
    String? lastEditor,
    String? updatedAt,
    String? creator,
    String? createdAt,
  }) {
    return RegionCountry(
      zhName: zhName ?? this.zhName,
      code2: code2 ?? this.code2,
      code3: code3 ?? this.code3,
      codeNum: codeNum ?? this.codeNum,
      dialCode: dialCode ?? this.dialCode,
      continent: continent ?? this.continent,
      localCode: localCode ?? this.localCode,
      enabled: enabled ?? this.enabled,
      localName: localName ?? this.localName,
      phoneArea: phoneArea ?? this.phoneArea,
      postalCode: postalCode ?? this.postalCode,
      domain: domain ?? this.domain,
      translationCount: translationCount ?? this.translationCount,
      lastEditor: lastEditor ?? this.lastEditor,
      updatedAt: updatedAt ?? this.updatedAt,
      creator: creator ?? this.creator,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

const regionCountries = [
  RegionCountry(
    zhName: '中国',
    code2: 'CN',
    code3: 'CHN',
    codeNum: '156',
    dialCode: '86',
    continent: 'AS1',
    localCode: 'zh-CN',
    localName: '中国',
    phoneArea: '00',
    postalCode: '999001',
    domain: '.cn',
    translationCount: 4,
  ),
  RegionCountry(
    zhName: '美国',
    code2: 'US',
    code3: 'USA',
    codeNum: '840',
    dialCode: '1',
    continent: 'AS4',
    localCode: 'en-US',
    localName: 'United States (the)',
    phoneArea: '011',
    postalCode: '999039',
    domain: '.com',
    translationCount: 4,
    enabled: false,
  ),
  RegionCountry(
    zhName: '越南',
    code2: 'VN',
    code3: 'VNM',
    codeNum: '704',
    dialCode: '84',
    continent: 'AS1',
    localCode: 'vi-VN',
    localName: 'Việt Nam',
    phoneArea: '00',
    postalCode: '999064',
    domain: '.vn',
    translationCount: 3,
  ),
  RegionCountry(
    zhName: '加纳',
    code2: 'GH',
    code3: 'GHA',
    codeNum: '288',
    dialCode: '233',
    continent: 'AS3',
    localCode: 'en-GH',
    localName: 'Ghana',
    phoneArea: '00',
    postalCode: '999025',
    domain: '.gh',
    translationCount: 2,
  ),
  RegionCountry(
    zhName: '法国',
    code2: 'FR',
    code3: 'FRA',
    codeNum: '250',
    dialCode: '33',
    continent: 'AS2',
    localCode: 'fr-FR',
    localName: 'France',
    phoneArea: '00',
    postalCode: '999020',
    domain: '.fr',
    translationCount: 4,
  ),
  RegionCountry(
    zhName: '俄罗斯',
    code2: 'RU',
    code3: 'RUS',
    codeNum: '643',
    dialCode: '7',
    continent: 'AS2',
    localCode: 'ru-RU',
    localName: 'Россия',
    phoneArea: '810',
    postalCode: '999030',
    domain: '.ru',
    translationCount: 1,
    enabled: false,
  ),
];
