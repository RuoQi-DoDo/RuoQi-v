# RuoQi-v 项目命令
# ─── 微服务选择 ─────────────────────────────────────
# 服务名对应 backend/route/route_cfg.v 的条件编译分支，默认 all（单体，全部路由）：
#   all 单体 / fms 文件 / iam 核心（身份+工作空间）/ job 任务 / mcms 消息 /
#   pay 支付 / tenant 租户 / platform 平台 / mcp 基础资料（/base + /mcp）/
#   db 数据库初始化（/database）
# 用法：just run -d mcp -gc vgc；just build -b amd64；just build-prod -d platform
# 用 bash 执行 recipe：time 是 bash 保留字，默认的 sh(dash) 里不存在

set shell := ["bash", "-uc"]

# ─── 后端 ───────────────────────────────────────────

# 开发热加载（watch）；额外参数原样传给 V，如 -b amd64、-gc vgc、-d mcp
run *args:
    cd backend && env V3_PARALLEL_MONOMORPHIZE=1 v {{ args }} -no-retry-compilation -d trace_orm -d veb_livereload watch run ./main -f etc/config_dev.toml

# 开发热加载 + ownership checking；默认 -gc none，额外参数可覆盖默认值
run-ownership_checking *args:
    cd backend && v -ownership -autofree -gc none {{ args }} -stats -no-retry-compilation -d trace_orm -d veb_livereload watch run ./main -f etc/config_dev.toml

# 非 prod 编译到 backend/app；额外参数原样传给 V
build *args:
    cd backend && time v {{ args }} -stats -no-retry-compilation -o app ./main

# 非 prod ownership checking 编译；默认启用 ownership/autofree 和 -gc none
build-ownership_checking *args:
    cd backend && time v -ownership -autofree -gc none {{ args }} -stats -no-retry-compilation -o app ./main

# prod 编译到 backend/app；相比 build 额外启用 -prod
build-prod *args:
    cd backend && time v -prod {{ args }} -stats -no-retry-compilation -o app ./main

# prod + ownership checking；默认启用 ownership/autofree 和 -gc none
build-prod-ownership_checking *args:
    cd backend && time v -prod -ownership -autofree -gc none -stats -no-retry-compilation {{ args }} -o app ./main

# ─── 前端 ──────────────────────────────────────────
get-frontend:
    cd frontend && flutter pub get

analyze-frontend:
    cd frontend && melos analyze

test-frontend:
    cd frontend && melos test

gen-frontend:
    cd frontend && melos gen

# web 映射到 web-server；传入 linux、chrome 等值时直接作为 Flutter 设备使用。
# Web 端统一使用本地 CanvasKit，避免受限网络访问 gstatic CDN 时页面一直加载。
# LUCI_CONTEXT 会让 Flutter Web Debug 将 DDC 并发模块池从 1000 降到 100，
# 避免大模块图在 Chrome / DevTools 下因请求过并发而卡在启动阶段。
run-platform target="web" port="51000":
    cd frontend/apps/platform-pc && LUCI_CONTEXT="${LUCI_CONTEXT:-1}" flutter run -d {{ if target == "web" { "web-server" } else { target } }}{{ if target == "web" { " --web-port " + port + " --no-web-resources-cdn" } else { "" } }}

run-business target="web" port="51002":
    cd frontend/apps/business-pc && LUCI_CONTEXT="${LUCI_CONTEXT:-1}" flutter run -d {{ if target == "web" { "web-server" } else { target } }}{{ if target == "web" { " --web-port " + port + " --no-web-resources-cdn" } else { "" } }}

# 不传 target 时交给 Flutter 选择设备；传 web 仍启动 Web。

# 构建模式可直接传：just run-app --release / --profile / --debug
run-app target="" port="51003":
    cd frontend/apps/app-miniapp && LUCI_CONTEXT="${LUCI_CONTEXT:-1}" flutter run{{ if target == "--release" { " --release" } else { if target == "--profile" { " --profile" } else { if target == "--debug" { " --debug" } else { if target == "web" { " -d web-server --web-port " + port + " --no-web-resources-cdn" } else { if target != "" { " -d " + target } else { "" } } } } } }}

# 一条命令并行拉起全部 3 个原型 + 静态入口页（51090）。
# 打开 http://localhost:51090 一页点进所有端；Ctrl-C 全部停止。
# 覆盖示例：just run-apps chrome 51010 51099

# 也可用环境变量：DEVICE=chrome BASE_PORT=51010 HUB_PORT=51099 just run-apps
run-apps device=env_var_or_default("DEVICE", "web-server") base_port=env_var_or_default("BASE_PORT", "51000") hub_port=env_var_or_default("HUB_PORT", "51090"):
    DEVICE={{ device }} BASE_PORT={{ base_port }} HUB_PORT={{ hub_port }} ./frontend/tools/dev_all.sh

# 构建目标写在命令末尾，如：just build-platform web、just build-app apk、just build-app aab。
build-platform target="web":
    cd frontend/apps/platform-pc && flutter build {{ target }}{{ if target == "web" { " --no-web-resources-cdn" } else { "" } }}

build-business target="web":
    cd frontend/apps/business-pc && flutter build {{ target }}{{ if target == "web" { " --no-web-resources-cdn" } else { "" } }}

build-app target="web":
    cd frontend/apps/app-miniapp && flutter build {{ if target == "aab" { "appbundle" } else { target } }}{{ if target == "web" { " --no-web-resources-cdn" } else { " --no-tree-shake-icons" } }}

# 依次构建全部 3 个前端 Web 产物。
build-frontend:
    just build-platform web
    just build-business web
    just build-app web

# ─── 工具 ──────────────────────────────────────────
kill:
    lsof -ti :9009 | xargs -r sudo kill -9
