基础资料服务

时区数据库（`timezone`）由“时区渠道 + 同步适配器”组成。渠道配置保存在
`base_time_zone_source`，其中 `provider` 选择同步适配器，`is_active` 标记当前
时区数据库使用的渠道。当前内置适配器 `iana` 通过 IANA `tzdata-latest.tar.gz`
同步：

- `GET /platform/system/base/timezone/all`：管理端查询数据源状态与时区快照
- `POST /platform/system/base/timezone/sync`：按 `sourceCode` 同步指定渠道；留空时
  同步当前启用渠道，下载、编译后原子替换时区快照并将其设为当前渠道
- `GET /base/timezone/all`：各端只读查询

同步需要运行环境提供 `zic`（通常随系统 `tzdata` 包安装），也可通过
`RUIQI_ZIC_PATH` 指定可执行文件路径；数据下载地址可通过
`RUIQI_IANA_TZDATA_URL` 覆盖。

接入新的时区供应商时，在 `time_zone_provider.v` 中注册新的 provider 分支并实现
对应的 `TimeZoneSnapshot` 转换；同步入口、渠道状态和数据库快照替换逻辑无需修改。
