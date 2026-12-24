import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/console/review/review_store.dart';
import 'package:ruoqi_platform_pc/tenant/operations_nav.dart';

void main() {
  test('商业运营菜单与业务端租户控制台契约保持一致', () {
    OperationsNavItem? navItemById(String id) {
      for (final section in operationsNavSections) {
        for (final item in section.items) {
          if (item.id == id) return item;
        }
      }
      return null;
    }

    for (final linkage in tenantConsoleLinkages) {
      for (final (index, navId) in linkage.platformNavIds.indexed) {
        final item = navItemById(navId);
        expect(
          item,
          isNotNull,
          reason: '业务端 ${linkage.businessLabel} 映射的商业运营菜单 $navId 不存在',
        );
        expect(
          item!.label,
          linkage.platformLabels[index],
          reason: '$navId 的菜单文案与联动契约不一致',
        );
      }
    }

    final allNavIds = {
      for (final section in operationsNavSections)
        for (final item in section.items) item.id,
    };
    final documentedNavIds = {
      for (final linkage in tenantConsoleLinkages) ...linkage.platformNavIds,
      ...platformOnlyOperationsNavIds,
    };
    expect(
      allNavIds.difference(documentedNavIds),
      isEmpty,
      reason: '新增商业运营菜单时，需要同步更新 tenantConsoleLinkages 或 platformOnlyOperationsNavIds',
    );
  });

  test('平台订阅审核只接收平台审核型应用', () {
    expect(
      reviewAppDefinitions.map((app) => app.id).toSet(),
      platformReviewTenantApplications.map((policy) => policy.id).toSet(),
    );
    expect(
      tenantApplicationAccessPolicyById('tospinomall')?.requiresPlatformReview,
      isFalse,
    );
  });
}
