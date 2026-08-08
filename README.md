# 销途 AI CRM

面向国内 B2B 销售团队的 AI 客户管理系统。产品范围见 [PRD.md](./PRD.md)。

## 已实现

- 销售作战台：AI 晨报、关键指标、销售全链路、优先跟进和实时动态
- 线索 CRUD、查重、分配、跟进、待办以及线索转客户/商机
- 客户档案、国内省市区地址、统一社会信用代码、联系人和客户 360
- 商机 CRUD、阶段推进、跟进待办、阶段历史、销售看板和人民币加权预测
- 产品库 CRUD、人民币阶梯价格和客户分级价格
- 人民币报价单、服务器自动计价、国内运费、税额、账期和报价预览
- JWT 登录、租户隔离、RBAC、审计日志和 PostgreSQL 迁移

销售作战台及 AI 助手目前包含演示数据，不包含真实大模型调用。

## 技术栈

- 前端：React、TypeScript、Vite
- 后端：Fastify、TypeScript、Zod
- 数据库：PostgreSQL

## 本地启动

```powershell
npm install
Copy-Item .env.example .env
./database/init-db.ps1
npm run create-admin
```

分别启动前端和 API：

```powershell
npm run dev
npm run dev:api
```

前端默认地址为 `http://127.0.0.1:5173`，后端默认地址为 `http://127.0.0.1:3001`。

## 验证

```powershell
npm run build
npm run build:api
npm run test:api
npm run test:customers
npm run test:opportunities
npm run test:products-quotes
```

## 数据模型约定

- 所有业务金额统一使用人民币 `CNY`，数据库使用定点数存储。
- 客户和线索使用省、市、区县及详细地址描述国内区域。
- 产品价格按数量和客户等级匹配，不维护外币或海外区域价格。
- 报价总额由产品小计、国内运费、整单折扣和税额组成。
- 时间统一存储为 UTC，界面按 `Asia/Shanghai` 展示。
- 已部署结构只通过新的编号迁移演进，不改写历史迁移。
