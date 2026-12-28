基础资料服务

时区数据库（`timezone`）通过 IANA 官方 `tzdata-latest.tar.gz` 在线同步：

- `GET /platform/system/base/timezone/all`：管理端查询数据源状态与时区快照
- `POST /platform/system/base/timezone/sync`：下载、编译并原子替换时区快照
- `GET /base/timezone/all`：各端只读查询

同步需要运行环境提供 `zic`（通常随系统 `tzdata` 包安装），也可通过
`RUIQI_ZIC_PATH` 指定可执行文件路径；数据下载地址可通过
`RUIQI_IANA_TZDATA_URL` 覆盖。
