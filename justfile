# RuoQi-v 项目命令
# ─── 微服务选择 ─────────────────────────────────────
# 服务名对应 backend/route/route_cfg.v 的条件编译分支，默认 all（单体，全部路由）：
#   all 单体 / fms 文件 / iam 核心（身份+工作空间）/ job 任务 / mcms 消息 /
#   pay 支付 / tenant 租户 / platform 平台 / mcp 基础资料（/base + /mcp）/
#   db 数据库初始化（/database）
# 用法：just run -d mcp -gc vgc、just build -d fms -b amd64、just build-prod -d platform
# 用 bash 执行 recipe：time 是 bash 保留字，默认的 sh(dash) 里不存在

set shell := ["bash", "-uc"]

# ─── 后端 ───────────────────────────────────────────

# 带 watch 的开发模式；默认 tcc，额外参数原样传给 V，如 -b amd64、-gc vgc
run *args:
    cd backend && env V3_PARALLEL_MONOMORPHIZE=1 v {{ args }} -no-retry-compilation -d trace_orm -d veb_livereload watch run ./main -f etc/config_dev.toml

# 单次运行开发配置；默认 tcc + GC=none，后面的 GC/后端参数可覆盖默认值
run-ownership_checking *args:
    cd backend && v -ownership -autofree -gc none {{ args }} -no-prealloc -stats -no-retry-compilation -d trace_orm run ./main -f etc/config_dev.toml

# 非 prod 编译到 backend/app；默认 tcc，额外参数原样传给 V
build *args:
    cd backend && time v {{ args }} -no-prealloc -stats -no-retry-compilation -o app ./main

# 非 prod ownership checking 编译到 backend/app；默认 tcc + ownership/autofree + GC=none
build-ownership_checking *args:
    cd backend && time v -ownership -autofree -gc none {{ args }} -no-prealloc -stats -no-retry-compilation -o app ./main

# 生产编译到 backend/app；默认 C 后端 + ownership + prod，额外参数原样传给 V
build-prod *args:
    cd backend && time v {{ args }} -ownership -prod -stats -o app ./main

# 生产 ownership checking 编译到 backend/app；默认 C 后端 + ownership/autofree + GC=none + prod
build-prod-ownership_checking *args:
    cd backend && time v -ownership -autofree -gc none -prod -stats {{ args }} -o app ./main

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
run-platform target="web" port="51000":
    cd frontend/apps/platform-pc && flutter run -d {{ if target == "web" { "web-server" } else { target } }}{{ if target == "web" { " --web-port " + port } else { "" } }}

run-business target="web" port="51002":
    cd frontend/apps/business-pc && flutter run -d {{ if target == "web" { "web-server" } else { target } }}{{ if target == "web" { " --web-port " + port } else { "" } }}

# 不传 target 时交给 Flutter 选择设备；传 web 仍启动 Web。
# 构建模式可直接传：just run-app --release / --profile / --debug
run-app target="" port="51003":
    cd frontend/apps/app-miniapp && flutter run{{ if target == "--release" { " --release" } else if target == "--profile" { " --profile" } else if target == "--debug" { " --debug" } else if target == "web" { " -d web-server --web-port " + port } else { if target != "" { " -d " + target } else { "" } } }}

# 一条命令并行拉起全部 3 个原型 + 静态入口页（51090）。
# 打开 http://localhost:51090 一页点进所有端；Ctrl-C 全部停止。
# 覆盖示例：just run-apps chrome 51010 51099

# 也可用环境变量：DEVICE=chrome BASE_PORT=51010 HUB_PORT=51099 just run-apps
run-apps device=env_var_or_default("DEVICE", "web-server") base_port=env_var_or_default("BASE_PORT", "51000") hub_port=env_var_or_default("HUB_PORT", "51090"):
    DEVICE={{ device }} BASE_PORT={{ base_port }} HUB_PORT={{ hub_port }} ./frontend/tools/dev_all.sh

# 构建目标写在命令末尾，如：just build-platform web、just build-app apk、just build-app aab。
build-platform target="web":
    cd frontend/apps/platform-pc && flutter build {{ target }}

build-business target="web":
    cd frontend/apps/business-pc && flutter build {{ target }}

build-app target="web":
    cd frontend/apps/app-miniapp && flutter build {{ if target == "aab" { "appbundle" } else { target } }}{{ if target == "web" { "" } else { " --no-tree-shake-icons" } }}

# 依次构建全部 3 个前端 Web 产物。
build-frontend:
    just build-platform web
    just build-business web
    just build-app web

# ─── 工具 ──────────────────────────────────────────
kill:
    lsof -ti :9009 | xargs -r sudo kill -9
