# 订单经营分析演示

这个场景将合成订单数据接入上游 DataAgent，通过真实的 MySQL 查询验收从自然语言到 SQL 的链路。数据由客户、订单和订单明细三张关系表组成，覆盖一单多行、退款、取消和跨月边界。

## 启动环境

准备 JDK 17+、Node.js 22+、pnpm 11+、Docker Compose 和可用的模型。下面的命令在仓库根目录通过 PowerShell 执行。

```powershell
$env:DEMO_MYSQL_ROOT_PASSWORD = Read-Host '为本地演示数据库设置管理员密码'
docker compose -f demo/compose.yaml up -d --wait
.\mvnw.cmd -pl data-agent-management '-Dspring-boot.run.profiles=h2' spring-boot:run
```

后端使用内存 H2 保存管理配置，默认端口为 8065，重启后需要重新录入模型和数据源。分析使用独立的 MySQL 容器。另开一个终端启动前端。

```powershell
Set-Location data-agent-frontend-nuxt
pnpm install
pnpm dev
```

## 配置智能体

1. 打开 `http://localhost:3000`，在模型配置页填写服务地址、模型名和 API 密钥，按需配置嵌入模型。
2. 新增 MySQL 数据源。主机为 `127.0.0.1`，端口为 `13306`，数据库为 `portfolio_orders`。用户为 `portfolio_reader`，演示口令在 [orders.sql](orders.sql) 最后一段。该账号只有这个数据库的查询权限。
3. 新建智能体，绑定数据源并启用 `customers`、`orders` 和 `order_items`。检查表结构是否同步，在业务知识配置中登记下列口径。
4. 在智能体调试页选择 NL2SQL 或显示 SQL 结果模式，提交下方问题，查看生成 SQL 和查询结果。

| 业务术语 | 口径 |
| --- | --- |
| 地区 | `customers.region` |
| 已支付订单 | `orders.status = 'paid'`，退款和取消订单排除 |
| 订单数 | 对 `orders.id` 去重，避免一单多条明细重复计数 |
| 销售额 | 汇总 `order_items.quantity * order_items.unit_price` |
| 统计月份 | 以 `orders.ordered_at` 划分，使用左闭右开区间 |

## 验收

向智能体提问「统计 2026 年 10 月各地区已支付订单数和销售额，按销售额从高到低排列」。

| 地区 | 已支付订单数 | 销售额 |
| --- | ---: | ---: |
| 华东 | 2 | 375.00 |
| 华北 | 2 | 350.00 |
| 华南 | 1 | 180.00 |

可直接运行对照 SQL 读取数据库结果。出现差异时，优先核对连接后的订单去重、日期上界和状态过滤。

```powershell
Get-Content -Raw demo/verify.sql |
  docker compose -f demo/compose.yaml exec -T orders-db sh -c 'mysql --default-character-set=utf8mb4 -uroot -p"$MYSQL_ROOT_PASSWORD" portfolio_orders'
```

演示结束后可运行 `docker compose -f demo/compose.yaml stop` 暂停数据库。
