import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_business_pc/home_page.dart';

void main() {
  test('业务端控制台所有菜单都有商业运营联动映射', () {
    final mappedSections = <String>{};
    for (final linkage in tenantConsoleLinkages) {
      expect(
        mappedSections.add(linkage.businessSection),
        isTrue,
        reason: '${linkage.businessSection} 不应重复配置映射',
      );
      expect(
        linkage.platformNavIds.length,
        linkage.platformLabels.length,
        reason: '${linkage.businessSection} 的商业运营菜单 ID 与文案数量必须一致',
      );
    }

    for (final section in BusinessConsoleSection.values) {
      expect(
        tenantConsoleLinkageForBusinessSection(section.name),
        isNotNull,
        reason: '${section.label} 缺少与商业运营的联动说明',
      );
    }
    expect(
      mappedSections,
      BusinessConsoleSection.values.map((section) => section.name).toSet(),
    );
  });
}
