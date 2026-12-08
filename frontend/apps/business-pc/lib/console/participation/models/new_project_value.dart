// 创建项目表单的返回结果。
class NewProjectValue {
  const NewProjectValue({
    required this.name,
    required this.workspace,
    required this.edition,
  });

  final String name;
  final String workspace;
  final String edition;
}
