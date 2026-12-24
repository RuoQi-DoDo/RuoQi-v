import 'package:material_ui/material_ui.dart';

import '../../../console/review/qualification_review_page.dart';
import '../../../console/review/review_store.dart';

/// 资质列表（运营后台）——只读展示企业资质档案。
class QualificationListPage extends StatelessWidget {
  const QualificationListPage({super.key, required this.store});

  final PlatformReviewStore store;

  @override
  Widget build(BuildContext context) {
    return QualificationReviewPage(
      store: store,
      readOnly: true,
      pageTitle: '资质列表',
      description: '查看企业主体、法定代表人证件、有效期及当前资质状态。',
      listTitle: '企业资质列表',
    );
  }
}
