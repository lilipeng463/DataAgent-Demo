# DataAgent Demo

通过自然语言查询业务数据库。演示使用三张合成订单表，可以查看生成的 SQL，并用对照查询核对结果。

## 环境要求

- JDK 17+
- Node.js 22+、pnpm 11+
- Docker 和 Docker Compose
- 可用的对话模型；需要使用语义检索时配置嵌入模型

## 安装与运行

按[运行说明](demo/README.md)启动数据库、后端与前端，配置模型和数据源，然后执行示例查询。

| 目录 | 用途 |
| --- | --- |
| `data-agent-management/` | Spring Boot 后端和 DataAgent 工作流 |
| `data-agent-frontend-nuxt/` | Nuxt 前端 |
| `demo/` | 数据库配置、示例数据与对照 SQL |

上游：[Spring AI Alibaba DataAgent](https://github.com/spring-ai-alibaba/DataAgent/tree/000e97f7ee07de7c0de8d25b5f7e3e8996eb1ff3) · [Apache 2.0](LICENSE)
