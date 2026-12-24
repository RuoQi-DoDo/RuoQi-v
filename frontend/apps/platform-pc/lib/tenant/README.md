# operations（运营后台）

按左侧菜单一个板块一个目录，目录名与板块名一一对应，方便定位每个板块下的页面：

| 目录 | 内容 |
| --- | --- |
| `tenant_module/` | 客户列表、成员管理、开户审核、客户设置 |
| `team_space_module/` | 客户团队、角色权限、团队设置 |
| `project_module/` | 客户应用、应用设置、订阅计费、订阅/变更/退订审核 |
| `qualification_module/` | 企业资质列表 |
| `API授权/` | API Token |

- `operations_console_dialog.dart`：运营后台入口弹窗（根目录）。
- `operations_sidebar.dart`：左侧树形菜单（板块 → 页面）。
- `operations_action_dialog.dart`：内容区内嵌动作面板工具，供各板块页面复用。
- `operations_preview.dart`：未接入业务页的菜单项回退到原型预览。
- 各目录下与页面同名的 `.dart` 原型页为原
  Mockplus 转换产物，仅原型预览用，业务页接入后按需删除。

个人中心模块已移除；平台端仅保留工作台、系统管理、商业运营和 WMS 控制台。
