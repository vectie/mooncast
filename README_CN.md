<img align="right" src="assets/mooncast.svg" width="88" height="88" alt="MoonCast" />

# MoonCast

[English](README.md)

> **领域包与制作工作室 · 确定性管线 Alpha。** 剪辑器边界、供应商事实标准和商业发布门禁详见[产品契约](docs/PRODUCT_CONTRACT.md)。

MoonCast 是 MoonSuite 生态中面向版权合规 AIGC 制作的独立领域包与原生制作工作室。它围绕 3 至 8 分钟的品牌或 IP 剧集，将商业立项、版权核验、创意开发、分镜生成、非破坏性剪辑、审片反馈与交付归档收拢到一条可审计的证据链中。

本仓库本身可直接作为可安装的领域包源码使用：

```bash
moonbook pack inspect /path/to/mooncast
moonbook pack install /path/to/mooncast /path/to/workspace host-profile.json
```

移动端入口：

- [MoonCast Player for Android](mobile/player/README.md)：打开本地音视频并支持原生播放与可拖拽的 Loppia 波形。
- [MoonCast Studio 移动端](mobile/studio/README.md)：连接 MoonCast 服务，复用与 Lepusa 应用一致的 Studio、Cut Editor、Player 及 Client Review 界面。

## 定位与职责边界

MoonCast 只管辖媒体制作领域的契约、策略与数据结构，具体覆盖 G0 至 G7 门禁、供应商路由方案、资产血缘、连贯性校验、质检、剪辑、交付包、分发回执及单位经济账。系统其余职责严格外置：

| 组件 | 职责范围 |
| --- | --- |
| MoonCast | 媒体制作领域模型、G0–G7 门禁、创意工作区图校验、冻结执行计划、资产血缘、剪辑决策及交付证据 |
| MoonFlow | 阶段编排与外部副作用执行调度 |
| MoonClaw | 智能体推理与运行时行为 |
| MoonGate | 供应商接入与宿主注入凭证管理 |
| MoonDesk / MoonBook / MoonLib / Moonstat | 应用承载与通用包投影消费，不内嵌媒体制作策略 |

MoonCast 对外仅暴露三个产品界面：Studio、Cut Editor 与 Client Review。仓库内不内置也不挂载 Bookkeeper 应用。最终交付物与结果证据通过现有外发队列封装为有序的 Bookkeeper 接入包，经由 MoonFlow 转交 MoonBook 侧规范的 Bookkeeper 与 Rabbita UI，MoonCast 本地仅保留外发证据、惰性传输值与外部回执索引。

关于发布与权限的硬性约束：

- 任何素材生成前必须通过版权与数据使用授权核验，每次尝试均记录供应商模型版本、源资产、提示词摘要、随机种子、成本、输出摘要及质检结果。
- 剪辑器只维护非破坏性时间线决策与不可变版本历史，渲染确定性测试夹具仅验证状态流转与复原能力，真实商业交付仍需实际供应商生成的完整剧集与客户验收回执。
- 所有审核与审批均采用追加记录，系统绝不隐式授予外部发布权限，外部渠道发布必须另行授权。

更多可执行所有权划分与分层验证模型见[职责与可测性](docs/RESPONSIBILITY_AND_TESTABILITY.md)。

## 核心能力

### 商业立项与需求接入

- **商业立项闭环**：付费制作经由包内商业接单流程进入，依次覆盖线索资格审查、不可变的 3 至 8 分钟报价单、具名商业/制作/客户决策、有限工作室产能排期、毛利与创始人耗时预测，最终精确转为草稿项目。详见[合同、报价、产能与项目接入](docs/contract-quote-capacity-intake.md)。该流程不推导 CRM、邮件、支付、日历或发布权限。
- **MoonWiki 需求导入**：Studio 可接收带版本号的 MoonWiki 需求与创意策略导出包，校验原始来源标识并经具名人工批准后绑定至项目简报、设定集和剧本。详见[MoonWiki 需求与创意策略接入](docs/moonwiki-needs-intake.md)。

### 长篇制作管线与创意工作区

- **v0.2 长篇制作路径**：在原有 12 秒本地预览基础上，补充持久化项目、剧集/场次/镜头树、G0–G7 证据门禁、版权与设定锁定、剧本/分镜/动态分镜审批、模型路由、预算上限控制、不可变镜头尝试记录与 3 至 8 分钟母版合成。仓库内置的确定性供应商可在数秒内产出含内嵌字幕流、可见 AI 标识与完整 SHA-256 血缘的 3 分钟 H.264/AAC 夹具。
- **创意工作区图（Creative Workspace）**：从包清单投影强类型节点定义，禁用任意代码执行节点。支持确定性选中输出规划、持久化图修订与重启恢复、不可变资产库与对比晋升、Creative Capsules 安装发布、有界变体/映射/汇合/人工门禁控制，以及审阅门控的内置诊断与图差异修复。
- **多项目控制塔**：基于规范记录核算计划与实际成本、已验收时长、返工负担和边际贡献。缺失证据保持显式未知，绝不默算为零。详见[制作控制塔](docs/production-control-tower.md)。

### 剪辑、字幕、章节与离线审片工具集

Cut Editor 原生支持导入本地 Whisper JSON/TSV、Audacity 区域标签、SRT 与 WebVTT 字幕覆盖层，原始字节始终与版权回执绑定（详见[本地字幕导入](docs/local-transcript-import.md)）。此外，`cmd/` 目录下配备一组开箱即用的离线剪辑与审片工具：

- **逐字稿粗剪与 EDL/OTIO 互通**：
  - `cmd/transcript_reel`：按句检索并挑选口播片段导出 MP4 与重计时字幕，亦可通过 `transcript_reel export-edl` 直接导出 CMX3600 EDL（[逐字稿粗剪](docs/transcript-reels.md)、[多源逐字稿配方](docs/multi-source-transcript-reels.md)、[EDL 交接](docs/transcript-edl-handoff.md)）。
  - `cmd/edit_decisions` 与 `cmd/otio_import`：支持 CMX3600 EDL 与 OpenTimelineIO `.otio` 时间线的预览、导入与原生草稿续剪（[剪辑决策交换](docs/edit-decision-interchange.md)、[OTIO 时间线导入](docs/otio-timeline-import.md)）。
- **字幕校对、排版与多语合成**：
  - `cmd/caption_edit`、`cmd/caption_conform`、`cmd/caption_layout`、`cmd/caption_review`：支持 JSON 草稿编辑、两点同步、重剪随动对齐、换行分页与表格批量审校（[字幕编辑](docs/caption-editing.md)、[字幕随动](docs/caption-conforming.md)、[字幕排版](docs/caption-layout.md)、[字幕审校表](docs/caption-review.md)）。
  - `ass_captions`、`cmd/ttml_captions/main.mjs`、JSON3 接入与 `cmd/bilingual_captions`：支持 ASS/SSA、TTML、JSON3 字幕导入及双语字幕轨道合成（[ASS/SSA](docs/ass-captions.md)、[TTML](docs/ttml-captions.md)、[JSON3](docs/json3-captions.md)、[双语字幕](docs/bilingual-captions.md)）。
  - `caption_media` 与字幕替换：向 MP4/MKV 追加带语言标签的软字幕轨，或在保留其他轨道前提下替换单一语种字幕（[字幕媒体交换](docs/caption-media.md)、[字幕替换](docs/caption-replacement.md)）。
- **音轨与响度版本**：
  - `audio_media` 与 `audio_loudness`：导入同步多语或解说音轨，并对指定混音执行双遍响度测量与归一化对比，不改动原始音轨（[替代音轨导入](docs/audio-media.md)、[响度测量版本](docs/audio-loudness.md)）。
- **章节编排与场景索引**：
  - `cmd/chapters`、`cmd/chapter_conform`、`cmd/chapter_media`、`cmd/scene_index`：自动检测视觉切点生成候选章节，支持 FFmetadata 导入导出、重剪随动与无损写入 MP4/MKV（[时间线章节](docs/timeline-chapters.md)、[章节导入](docs/chapter-import.md)、[章节随动](docs/chapter-conforming.md)、[章节媒体](docs/chapter-media.md)、[本地场景索引](docs/scene-index.md)）。
- **便携审片与素材重连**：
  - `cmd/review_sheet` 与 `cmd/screening`：生成带抽帧缩略图的离线审片联系表，或打包带可检索字幕、章节跳转和全轨同步校正能力的便携播放器（[视觉审片表](docs/visual-review-sheet.md)、[离线全动态审片](docs/offline-screening.md)、[审片字幕同步](docs/screening-caption-sync.md)）。
  - `project_collect` 与素材重连工具：归档可移植编辑目录，并通过 SHA-256 与文件大小核验迁徙后的离线素材（[项目归档](docs/project-collection.md)、[素材重连](docs/media-relinking.md)）。

## 仓库架构与目录布局

MoonCast 遵循 MoonSuite 产品标准 v2，目录按职责清晰分层（详见[产品结构](docs/PRODUCT_STRUCTURE.md)）：

| 层次 | 路径 | 说明 |
| --- | --- | --- |
| 领域模型与策略 | `production/`, `editor/domain/`, `kernel/` | 媒体制作概念、G0–G7 门禁与剪辑语义 |
| 应用服务 | `application/`, `studio_service/` | 领域记录用例与投影，不含通用智能体运行时 |
| 宿主与副作用 | `native_host/`, `execution/` | 带回执的进程、传输与供应商调用边界 |
| 领域包契约 | `pack.json`, `schemas/`, `integrations/` | 带版本的工具声明、证据结构、权限与交接契约 |
| 前端界面 | `ui/rabbita-mooncast/` | 基于 Rabbita 构建的 Studio、Cut Editor 与 Client Review |
| 入口装配 | `cmd/` | 轻量服务与离线命令行工具入口 |
| 验收与测试 | `docs/qualification/`, `*_test.mbt` | 端到端旅程、拒绝路径、恢复与跨产品联调验证 |

## 快速开始

### 构建并启动原生制作工作室

```bash
npm --prefix ui/rabbita-mooncast install --no-audit --no-fund
npm --prefix ui/rabbita-mooncast run build
MOONCAST_RABBITA_DIST=ui/rabbita-mooncast/dist \
MOONCAST_DATA_ROOT=var/native \
MOONCAST_PORT=4302 \
moon run cmd/studio
```

启动后在浏览器访问 <http://127.0.0.1:4302/apps/mooncast/studio>。同一个原生宿主同时托管 Studio、Cut Editor、私有 Client Review 路由、强类型 API、支持分段请求的媒体流以及编译后的 Rabbita 前端资源。部署环境必须显式配置经批准的媒体工具与供应商参数，应用本身不下载外部运行时，也不加载二级应用宿主。接口细节见[本地 Studio API](docs/local-studio-api.md)。

### 前端开发模式

开发 UI 时可将原生宿主运行在 8000 端口，并单独启动 Rabbita Vite 开发服务器：

```bash
MOONCAST_RABBITA_DIST=ui/rabbita-mooncast/dist MOONCAST_PORT=8000 moon run cmd/studio
npm --prefix ui/rabbita-mooncast run dev
```

## 验证与测试

全套边界检查、清单校验、编译测试和前端构建命令如下：

```bash
moon run cmd/pack_boundary
moon run cmd/manifest
moon check --target native --deny-warn
moon test --target native --deny-warn
npm --prefix ui/rabbita-mooncast run build
```

其中 `cmd/pack_boundary` 是严格默认拒绝的 MoonBit 原生边界扫描器，用于核验清单结构、编译清单一致性、包内引用、符号链接收拢及禁止的跨产品导入。整个运行时、校验、安装与 CI 链路均为纯 MoonBit/Rabbita 架构，源码切换记录保存在 `migrations/` 目录中。

运行原生测试时，默认会剥离调试符号以控制大型测试驱动的构建体量与内存占用，同时保持断言完全一致。仅在排查原生堆栈时才需要省略 `--strip`，避免因调试符号构建导致耗时和内存显著增加。

## 关键文档索引

- [产品契约（PRODUCT_CONTRACT.md）](docs/PRODUCT_CONTRACT.md)：成熟度定位、能力矩阵和商业发布门禁
- [产品结构（PRODUCT_STRUCTURE.md）](docs/PRODUCT_STRUCTURE.md)：标准目录映射与主旅程说明
- [职责与可测性（RESPONSIBILITY_AND_TESTABILITY.md）](docs/RESPONSIBILITY_AND_TESTABILITY.md)：平台与领域包边界及分层验证模型
- [本地 Studio API（local-studio-api.md）](docs/local-studio-api.md)：服务端点契约与请求响应结构
- [完整文档目录（docs/README.md）](docs/README.md)：设计决策、审片工作流、跨产品联动和验收用例索引
