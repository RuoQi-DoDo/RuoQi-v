# RuoQi Flutter UI

RuoQi 多项目 Flutter 巨仓（monorepo），基于 Dart 原生 pub workspace 与 [melos](https://melos.invertase.dev) 管理。
平台端保留 PC 外壳，平台账号中心以 `app-miniapp` 内的“平台管理”小程序承载；
业务端仍提供 App（移动端）与 PC（Web）两个 UI 项目。应用公共域 API 位于
`lib/api/`，小程序私有 API 与 DTO 位于各自的 `lib/miniapp/<name>/api/`。

## 目录结构

```
apps/
  platform-pc/               # 平台端 PC（ruoqi_platform_pc）：系统管理 / 运营后台
  business-pc/               # 业务端 PC（ruoqi_business_pc）：客户 / 商户 / 伙伴
  app-miniapp/               # 业务小程序宿主（ruoqi_app_miniapp）：客户 / 商户
packages/
  common/                    # 品牌主题、通用组件、端类型、营销组件
  network/                   # 网络基础设施（不绑定后端）
```

域 API 随应用壳走，不再是独立包。以业务端为例：

```
apps/business-pc/
  lib/api/console/            # 账户工作区登录与基础 DTO + 客户端
  lib/api/tms_merchant/       # TMS 商家 DTO + 客户端
  lib/api/tos_store/          # TOS 店铺 DTO + 客户端
  lib/console/                # 账户工作区、团队、应用壳等公共控制台
  lib/tms_merchant/           # TMS 商家业务页面
  lib/tos_advertiser/         # TOS 广告主业务页面
  lib/tos_store/              # TOS 店铺业务页面

apps/platform-pc/
  lib/api/console/            # 账户工作区接口预留
  lib/api/system/             # 系统管理域 DTO + 客户端
  lib/api/tenant/             # 租户运营接口预留
  lib/console/                # 账户工作区、团队、应用壳等公共控制台
  lib/system/                 # 系统管理页面
  lib/tenant/             # 租户运营页面
  lib/wms/                    # WMS 页面

apps/app-miniapp/
  lib/api/                    # 应用公共 IM / 客户域 API 与 DTO
  lib/app_shell.dart          # 共享应用壳与独立入口启动函数
  lib/pages/host/             # 公共业务宿主、底部导航与小程序交互
  lib/pages/im/               # 当前 IM 聊天业务首页
  lib/pages/contacts|discover|profile|settings|auth/  # 可复用公共页面
  lib/pages/account|display/  # 公共账号安全及界面与显示
  lib/pages/common/           # 公共页面主题、文案与组件
  lib/pages/index.dart        # 业务首页与公共页面导出
  lib/miniapp/ats/       # 企业直聘小程序：页面、资源、翻译与 api/
  lib/miniapp/hr/        # 人事小程序：页面、资源、翻译与 api/
  lib/miniapp/merchant/  # 商户小程序：页面、资源、翻译与 api/
  lib/miniapp/platform/  # 平台账号中心小程序：页面、资源、翻译与 api/
  lib/miniapp/tospino/   # Tospino 商城小程序：页面、资源、翻译与 api/
```

> 说明：应用包名统一使用 `ruoqi_` 前缀；移动小程序宿主目录为 `app-miniapp`，
> Dart 包名按语言规则写作 `ruoqi_app_miniapp`。`platform` 之类的裸名称会与
> pub.dev 上的同名包冲突，因此统一加前缀；共享包则直接叫 `common` / `network`。

### 目录命名

- 顶层目录表示业务领域、应用或控制台，例如 `system`、`operations`、`wms`、
  `console`、`tms_merchant`。
- 顶层目录不使用 `_pages` 泛化后缀；`system`、`operations`、`wms` 与平台 URL
  层级保持一致。
- 页面实现目录使用单数 `_page` 后缀，例如 `role_permissions_page/`、
  `team_settings_page/`。
- 单文件页面使用 `<name>_page.dart`；如果页面需要同目录的弹窗、模型或子视图，
  改为 `<name>_page/index.dart`，其余文件放在同一目录。
- 页面入口类统一使用 `Page` 后缀。只有同一文件里已经存在同名前缀的
  `Page` 外壳、另有一个可复用正文组件时，正文才使用 `Body` 后缀。
- 纯 `export` 汇总文件不是页面，不使用 `_page` 后缀，例如
  `console/participation.dart`、`console/team/team.dart`。
- `console` 表示跨领域应用壳和账户工作区，不是某一组页面的容器，因此不加
  `_pages`。

## 环境准备

Flutter 和 Java 版本固定在仓库根的 `mise.toml`（当前 Flutter `3.50.3`、
Java Temurin 17），CI 从同一个文件读取 Flutter 版本，本地请保持一致。

> 为什么必须钉版本：`meta` / `matcher` / `test_api` / `vector_math` 这几个传递依赖
> 由 Flutter SDK 精确钉住，SDK 版本一变，`frontend/pubspec.lock` 就会被 pub 改写；
> 而依赖集在运行中变化会让 dev server 拒绝热重载（`Hot reload rejected due to
> unsupported changes`）。

用 mise 管理：

```bash
mise install
flutter --version   # 应输出 3.50.3
java -version       # 应输出 17
```

手动安装：把 Flutter 3.50.3 和 JDK 17 分别安装到本地目录，再配置环境变量：

```bash
export JAVA_HOME="$HOME/opt/jdk-17"
export PATH="$JAVA_HOME/bin:$HOME/opt/flutter/bin:$HOME/.pub-cache/bin:$PATH"
flutter --version # 应输出 3.50.3
java -version     # 应输出 17
melos --version   # 首次使用前：dart pub global activate melos 6.3.3
```

升级 Flutter 时：改 `mise.toml` 的版本号 → `cd frontend && flutter pub get`
→ `dart pub global activate melos 6.3.3` → 提交更新后的 `frontend/pubspec.lock`，
CI 会自动切到新版本。Dart 升级后必须重新编译全局 Melos，否则旧 kernel 无法运行。

## 常用命令

```bash
# 安装依赖（在仓库根目录执行一次，解析整个 workspace）
flutter pub get

# 分析 / 测试全部包
melos analyze
melos test

# 重新生成 JSON 序列化代码（改过 lib/api 或 lib/miniapp/*/api 下的 models 后执行）
melos gen

# 运行某个端（App 或 PC）
melos run run:platform_pc
melos run run:app_miniapp
melos run run:business_pc
```

`app-miniapp` 由 `BusinessAppFrame` 管理全局设置和账号状态，
`BusinessHostPage` 组合业务首页、通讯录、发现、我的及小程序选择页。当前
`lib/main.dart` 将 `ImChatPage` 注入宿主的 `homeBuilder`；更换业务时替换首页
构建器即可，公共页面继续复用。ATS、HR、商户和平台管理由公共宿主
作为小程序打开。具体接入方式见 `apps/app-miniapp/lib/pages/README.md`。

## 分层约定

- `packages/network`：只提供「怎么发请求」的能力——超时、token 注入、统一错误；
  不含任何后端地址或接口。
- `packages/common`：品牌主题、通用组件、`RuoQiPlatform` 端类型与营销组件，
  三个 UI 端共用同一份，改一次三端生效。
- `apps/<壳>/lib/api/<域>/`：该应用壳自己的域 API 层（DTO + `<域>_api.dart` 客户端），
  `json_serializable` 生成 `*.g.dart`，改动后执行 `melos gen`；各端接口本来就不同，
  因此按端各持一份，互不牵连。
- `apps/app-miniapp/lib/miniapp/<name>/api/`：小程序私有 API 与 DTO。ATS、HR、
  商户、平台管理和 Tospino 的接口不得放到宿主的公共 `lib/api/`。
- `apps/<壳>/lib/<域>/`：该域的 UI 页面，按「应用壳 + 端类型」划分——平台 PC 位于
  `platform-pc`；平台账号中心已收敛为 `app-miniapp/lib/miniapp/platform` 小程序。
  业务端（客户 / 商户 / 伙伴）的页面放在同一个壳里，由工作台入口打开。

### 租户控制台与商业运营联动

`business-pc` 是租户侧控制台，`platform-pc/lib/tenant` 的商业运营是平台侧租户管理后台。
两端菜单、路由、共享 Store 和租户隔离规则统一登记在
`packages/common/lib/src/tenant_console_linkage.dart`。

新增或重命名任一端菜单时，必须同步更新该契约，并运行两端
`tenant_console_linkage_test.dart`。详细说明见：

- `apps/business-pc/lib/console/README.md`
- `apps/platform-pc/lib/tenant/README.md`

后端地址通过 `--dart-define` 注入，例如：

```bash
flutter run --dart-define=CUSTOMER_API_BASE_URL=https://customer.example.com
```

### 开发数据源切换

`platform-pc`、`business-pc` 和 `app-miniapp` 均支持开发态数据源切换。
开发构建可通过数据源入口在“原型数据 / 开发环境 / 测试环境 / 生产环境”之间切换。PC 端入口位于顶栏右侧；
`app-miniapp` 集中放在底部“我”页，进入后是独立的数据源页面。
业务域定义位于各自的 `lib/bootstrap/data_source.dart`。

也可以从启动参数指定初始值：

```bash
# 默认原型
flutter run -d chrome --dart-define=DATA_SOURCE=mock

# 默认开发环境，连接 http://127.0.0.1:9009
flutter run -d chrome --dart-define=DATA_SOURCE=dev

# 开发环境可覆盖本地后端地址
flutter run -d chrome \
  --dart-define=DATA_SOURCE=dev \
  --dart-define=RUIQI_DEV_API_BASE_URL=http://192.168.1.10:9009

# 默认测试环境
flutter run -d chrome \
  --dart-define=DATA_SOURCE=test \
  --dart-define=PLATFORM_API_BASE_URL=https://platform-test.example.com

# 默认生产环境
flutter run -d chrome \
  --dart-define=DATA_SOURCE=production

# 开发环境，WMS 暂时使用原型
flutter run -d chrome \
  --dart-define=DATA_SOURCE=dev \
  --dart-define=DATA_SOURCE_OVERRIDES=wms=mock
```

`DATA_SOURCE` 支持 `mock`、`prototype`、`dev`、`local`、`development`、
`api-dev`、`test`、`api`、`real`、`production`。
兼容旧的 `api`，会映射到测试环境；也可以使用
`DATA_SOURCE=api --dart-define=API_ENVIRONMENT=production`，或使用
`API_ENVIRONMENT=local` 指定开发环境。需要灰度迁移单个模块时，
可用 `DATA_SOURCE_OVERRIDES` 配置分域覆盖，格式为
`domain=mock|dev|test|production`。
当前尚未接入真实 API 的业务域在 API 模式下会明确展示“待接入”页，不会静默回退到
原型数据。完成某域 API 接入后，需要在对应 Repository 中按
`RuoQiDataSourceScope` 的模式选择 mock / API 实现，再将该域的 `apiAvailable`
改为 `true`。

### Web 本地资源

Flutter Web 默认从 `www.gstatic.com` 加载 CanvasKit。受限网络下终端虽然已提示
`lib/main.dart is being served`，浏览器仍可能一直停留在加载状态。
`just run-platform`、`just run-business`、`just run-app web` 及各 Web 构建命令已自动传入
`--no-web-resources-cdn`，改由本地服务提供渲染引擎；直接执行 `flutter run -d chrome`
或 `flutter build web` 时也需要加上该参数。

`app-miniapp` 当前包含 `customer`、`tospino`、`ats`、`hr`、`merchant` 和
`platform` 数据域。HR 已同时支持原型和真实 API；Tospino 目前只有真实 API 实现，
因此在原型模式下会继续使用测试环境。其他小程序的真实 API 尚未接入。
选择开发环境时，HR 和 Tospino 默认使用 `RUIQI_DEV_API_BASE_URL`
（`http://127.0.0.1:9009`），也可以分别通过 `HR_DEV_API_BASE_URL`、
`TOSPINO_DEV_API_BASE_URL` 和 `TOSPINO_DEV_SSO_BASE_URL` 覆盖。

数据源切换入口只在 Debug 开发构建中显示，Release / Profile 构建不会渲染入口。
Release 构建默认固定使用生产环境；如需构建测试包或其他固定模式，应在构建命令中
显式传入 `DATA_SOURCE`。切换入口本身不会进入生产界面。

## 端类型

| 域 | App（移动端） | PC（Web） |
|---|---|---|
| platform（系统管理 / 运营后台） | app-miniapp 的“平台管理”小程序 | apps/platform-pc |
| business（客户 / 商户 / 伙伴） | apps/app-miniapp（客户 / 商户） | apps/business-pc |

每个 App 在 `main.dart` 用 `RuoQiPlatformScope` 声明端类型（`RuoQiPlatform.mobile` / `pc`），
布局代码通过 `RuoQiPlatformScope.of(context)` 或 `RuoQiBreakpoints` 断点自适应。
断点常量为 `tablet: 600`、`desktop: 1024`。

## 新增域

1. 在对应的应用壳里新增 API 目录：普通业务域使用 `lib/api/<域>/`，小程序私有域
   使用 `lib/miniapp/<name>/api/`（DTO + 客户端，参考现有域）；
2. 在同一个壳里新增 `lib/<域>/` 页面目录与工作台入口卡片：

```bash
# PC 端 / App 端分别对应
apps/business-pc/lib/api/<域>/   +   apps/business-pc/lib/<域>/
apps/app-miniapp/lib/api/<域>/  +   apps/app-miniapp/lib/<域>/
```

3. 若该域需要独立的 App 壳（不走业务端），再按现有壳复制目录：

```bash
flutter create --org com.ruoqi --platforms android,ios,web apps/<name>_app
flutter create --org com.ruoqi --platforms web apps/<name>_pc
```

4. 两个工程的 `pubspec.yaml` 改为 `ruoqi_<name>_app` / `ruoqi_<name>_pc`，
   添加 `resolution: workspace`，接入共享包 `common` 与 `network`；
5. 根 `pubspec.yaml` 的 `workspace:` 加入新目录，`melos.yaml` 按需添加运行脚本。
