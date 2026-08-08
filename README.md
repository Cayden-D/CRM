# 航迹 AI CRM

面向外贸销售团队的 AI 客户管理系统。需求来源见 [PRD.md](./PRD.md)。

开发状态统一记录在 [DEVELOPMENT_PROGRESS.md](./DEVELOPMENT_PROGRESS.md)，后续功能变更必须同步更新该文件。

## 当前进度：阶段 3 / 交易闭环

已完成：

- React + TypeScript + Vite 基础工程
- 响应式应用框架与主导航
- 销售作战台：AI 晨报、关键指标、LTC 航线、优先跟进、实时动态
- JWT 登录、租户上下文、RBAC 与写操作审计
- 线索 CRUD、查重、分配、跟进、待办和客户/商机转化
- 客户档案、联系人 CRUD 与客户 360 聚合视图
- 商机 CRUD、阶段推进、跟进待办、阶段历史、销售看板与分币种加权预测
- 产品库 CRUD、多币种阶梯价格与规格管理
- 报价/PI 创建、服务器自动计价、贸易条款与报价预览
- 全局 AI 助手入口与写操作确认提示
- 订单模块的后续迭代占位

线索、客户、商机、产品和报价模块已经接入 Fastify API 与本地 PostgreSQL；销售作战台及 AI 助手目前仍包含原型数据，不包含真实大模型调用。

## 数据库

本地数据库使用 PostgreSQL，默认数据库名为 `ai_crm`。迁移位于 `database/migrations`。

```powershell
$env:CRM_DB_PASSWORD='your-password'
.\database\init-db.ps1
Remove-Item Env:CRM_DB_PASSWORD
```

脚本会按文件名顺序执行尚未应用的迁移，并将版本记录到 `schema_migrations`。数据库密码不会写入仓库。

## 本地运行

```bash
npm install
npm run dev
```

后端 API：

```bash
npm run dev:api
```

后端默认地址为 `http://127.0.0.1:3001`，健康检查为 `GET /api/health`。首次创建管理员时先设置 `CRM_ADMIN_PASSWORD`，再运行 `npm run create-admin`。

API 集成测试：

```bash
npm run build:api
npm run test:api
npm run test:customers
npm run test:opportunities
npm run test:products-quotes
```

生产构建检查：

```bash
npm run build
```

## 推荐迭代顺序

### 阶段 2：业务数据闭环

1. 设计 PostgreSQL 数据模型与迁移
2. 增加 API 服务、登录与 RBAC
3. 实现线索 CRUD、查重、分配、跟进和转化
4. 实现客户档案、联系人与 360 视图
5. 实现商机阶段推进与跟进计划

### 阶段 3：交易闭环

1. 产品库与多币种价格
2. 报价/PI 创建、审批与版本
3. 报价转订单、订单状态与履约
4. 汇率接口与回款计划

### 阶段 4：AI Base

1. 统一模型适配层与租户级配置
2. 自然语言意图识别和实体提取
3. 跟进记录结构化创建（确认后写入）
4. 客户 360 摘要与自然语言报表
5. AI 调用日志、脱敏与审计

### 阶段 5：集成与生产化

1. 邮件归档、语音转写
2. 私海分级、流失预警与复购预测
3. 自动化测试、性能、安全、备份与部署

## 工程约定

- 关键写操作必须有确认步骤，并记录审计日志。
- AI 生成字段与人工字段分开存储，保留置信度和生成时间。
- 所有核心实体默认包含租户标识，避免跨租户数据泄露。
- 金额使用定点数存储，币种使用 ISO 4217 代码；时间统一存 UTC，展示时按用户/客户时区转换。
