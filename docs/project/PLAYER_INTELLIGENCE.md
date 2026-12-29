# Mooncast Player · 从观看到可复用的作品

这是功能范围和验收标准。已实测的范围单列在文末。功能入口留在现有 Player，
默认观看，工具按需展开。原片不变，明确选择目录后才持续索引。

| 阶段 | 用户任务 | 验收 |
| --- | --- | --- |
| 1 预读 | 分析播放点前方 30–60 秒，在空闲时补全；复用源、音轨、语言的缓存 | 跳转优先、换语言不重识别、复播不重新计算；已对齐字幕偏差目标 ≤200 ms；音轨选择贯穿播放、转录和导出 |
| 2 理解 | 上下文纠错、术语记忆、区分说话人、点击词、局部重识别与翻译 | 原文、译文、修改可追溯；“字幕”只在用户确认后替换“字母” |
| 3 观看 | 旋转、裁切、镜像、缩放、比例、亮度和对比度；人声、降噪、均衡、同步、跳过静音、智能和分段倍速、逐句暂停；双语位置与悬停、快捷键、鼠标、偏好、置顶小窗 | 监看不改变原片或导出速度，偏好可恢复 |
| 4 资料库 | 指定 Vectie 目录自动收新片，跨移动识别，重复与相似片段、封面、章节、标签、系列、作者、主题、动态收藏、批量转录翻译和跨设备续看 | 重开后直接播放，不依赖最近 30 项；MoonCatch 可投递 |
| 5 找片段 | 原文、跨语言、画面语义、OCR、镜头与说话人组合搜索 | 结果指向原片时间而非文件名，保留上下文 |
| 6 Ask | 刚才、摘要、术语、对比、矛盾、收藏、跨片主题 | 播放证据、无证据时明确说明 |
| 7 创作 | 精彩片段、口头禅/静音/重复清理、脚本匹配、按时长多版本、补画面、主体竖构图、标题/简介/章节/封面和继续修改 | 提案经选择才进入 Reel，可编辑、可导出，不自动发布 |
| 8 工作流 | 目录→双语资料库；访谈→引文笔记；长片→短片候选；课程→章节与摘要；MoonBook→解说片；增量更新专题 | 可保存、换源重跑；明确区分文件交接和真实跨应用执行 |

## 借鉴和取舍

- [NanumPlayer](https://github.com/kimmingul/NanumPlayer)：预读音频。Mooncast 不要求等整片转录再播放。
- [Descript](https://help.descript.com/script-editing/correct-your-transcript)：改字与剪掉声音分开。
- [Final Cut Pro](https://support.apple.com/guide/final-cut-pro/ver65764b45/mac) 和 [Premiere](https://helpx.adobe.com/premiere/desktop/organize-media/file-organization/media-intelligence-and-search-panel.html)：搜出处、预览片段。
- [Ask YouTube](https://support.google.com/youtube/answer/14110396) 和 [Resolve IntelliScript](https://documents.blackmagicdesign.com/SupportNotes/DaVinci_Resolve_20_New_Features_Guide.pdf#page=25)：在观看时提问，从已有素材选择镜头。

## 部署原则

计算放在服务端。Mac 上沿用 Metal 的 Qwen3-ASR / Index。新权重只从 ModelScope
获取并放在 Vectie。LunaFlux 的部署接口与具体设备能力分开验证；不能把 Metal
服务的结果写成 LunaFlux 的实测。沿用现有 MoonBit 服务和 Rabbita。
对比时用相同文件、音轨、语速和目标语言，分别记录字幕生成与已缓存字幕的显示。

## 使用路径与本轮实现边界

1. 打开 Player → Captions，选 Translate to，再选 **Pre-read captions**。
   与 Live captions 互斥。按 12 秒分块，下一次请求优先当前播放点和后面三块，
   再补其他空白。换语言复用同一源、引擎和区间的识别。长文件第一次需要传给
   本机服务，不是流式上传即播即算；强噪声、连读和跨块断句可能影响对齐。
   已有人工稿优先于新识别。Keep missing lines 才写入草稿。
2. **Review current line** 可回听、重识别、按上下文给建议、重译、输入说话人和
   点击 Whisper 对齐的词。Apply & remember 记住这整句的替换，下次只预填候选。
   不是通用术语词典。声高和高低声部分组只是提示，不是同人识别或说话人分离。
   说话人标记、纠错、剪辑草稿、收藏和配方保存在当前浏览器或应用的本地存储中。
3. **Playback** 调整画面、语音增强、低频噪声过滤、低高频均衡和正向音频延时。
   监看设置不写入导出。Smart 加速字幕间隙，Skip gaps 跳过间隙，不判定其中
   是否有音乐或其他重要声音。Pause after line 依赖字幕结束点。A–B 区间可单独
   倍速。悬停字幕配合原有双语、位置、速度、拖动、快捷键和系统画中画。
   没有神经网络降噪、自由拖放双语轨或系统级窗口置顶。
4. **Library → Folder → Watch folder**：服务默认根目录为
   `/Volumes/Vectie/MoonSuite/Media`，可填它或其子目录，部署者可在启动前用
   `MOONCAST_LIBRARY_ROOT` 更改根。单一活动目录。后台每 20 秒遍历；关闭
   Mooncast 服务就停止。Stop watching 保留上一次目录清单。MoonCatch 等可把
   成片放入这个目录。未修改文件按路径和大小、修改时间复用；新路径按完整
   分块摘要认片。封面灰度平均哈希只用于相似候选，不代表片段级重复检测。
   位置每约 12 秒写回同一个服务，不是各自独立安装之间的云同步。
5. **Index videos** 可批量选声音、镜头或两者；单片展开文件名选 Index video。
   文件自动发现与昂贵的模型分析分开，后者由用户触发，在当前 Player 会话中
   逐块执行，中断可重跑。模型索引当前保留一个翻译目标。每个 12 秒区间
   在缩小画面上以 5 fps 找切点，取代表帧做视觉描述和 OCR，不是逐帧识别。
   Find 对原文、译文、标签、说话人和镜头描述作文本匹配，空格组合多个条件；
   这是描述检索，不是向量相似度。界面展示前 40 条，缩小范围可继续查。
6. **Ask library** 在筛选范围内选最多 60 条、约 15 KB 的素材，不保证覆盖
   一部长片。普通 Ask 只展示有逐字匹配的答案；时间和文件来自本地索引，
   模型只选编号。相符不等于答对，请点回原片。摘要、比较、矛盾、术语及
   创作任务是生成式草案，仍可能有误。没有转录或画面索引时先建立索引。
7. **Add to reel** 或选择 15/30/60 秒上限，再在 Reel 中调整顺序、入出点、
   比较版本和导出。剪辑建议基于已有片段，排除整句口头禅、重复和重叠，
   不自动删掉句中停顿。Portrait MP4 按每个片段开头的主体横坐标裁切，
   无分析时居中，不是帧间跟踪。封面从文件详情下载；章节标记取自引用时间。
8. **Workflows** 可保存模板名、任务、语言和主题，换源重跑已索引材料。
   包括双语库、采访笔记、候选短片、课程章节、专题摘要。引用可输出
   Markdown 和含 heading/paragraphs 的 JSON；Create from an article 复用
   现有文章转分镜、配音和成片路径。属于文件交接，不代表已连接 MoonBook、
   MoonFind 或其他应用的在线任务队列，也不会自动发布。

## 推理服务与复现

- M4 默认沿用本机 18731 的 Qwen3-ASR 和 18732 的 Index Translate。
  本轮只新增 ModelScope `ggml-org/Qwen3-VL-2B-Instruct-GGUF` 的
  `Qwen3-VL-2B-Instruct-Q8_0.gguf` 和同版本 `mmproj-` 文件，
  位于 Vectie 的 MoonSuite/models。视觉、问答、纠错使用用户 LaunchAgent
  `dev.vectie.mooncast.vision` 的 127.0.0.1:18733。服务由本机已有
  llama-server 提供，别名 mooncast-vision；GGUF 不随应用分发。
- LunaFlux 不是这个 M4 的 Metal 推理内核。对照本地 LunaFlux cfe65d9d 的
  MiniCPM-V 媒体聊天测试，服务端支持将图文聊天指定到已有的 LunaFlux 服务：
  启动应用前在**服务进程环境**设置 `MOONCAST_LUNAFLUX_URL`（HTTPS 基地址
  或本机转发地址，不含 /v1、末尾无斜线）、`MOONCAST_LUNAFLUX_MODEL`
  和可选的 `MOONCAST_LUNAFLUX_HEADERS`（操作员提供的 curl header 文件路径）。
  启用后会将所选摘录及分析帧发送到该地址，需确认数据边界。配置失败不改走
  其他模型。没有配置时使用本机服务。配置只路由图文推理及本地文本助手，
  不改变 ASR、Whisper 对齐和 Index。未连接 CUDA 节点做端到端实测。

## 验收记录 · 2026-12-29

- 从独立 Git 工作副本构建，避免把并行的 MoonCatch CLI 工作带入 app。
  原生测试 372/372，Rabbita JS 190/190。原生服务和命令行入口格式检查通过。
  前端目录整体格式检查仍报告原有桥接文件（包括 player_captions.mbt）；没有
  为此重排整段既有绑定。构建工具对大 JS chunk 有提醒。
- 浏览器初始界面按 1440×900、1280×720、390×844 复核。保持原有深色画布、
  薄分隔线、薄荷色主操作，Library 和 Reel 仍位于画面之外、侧栏按需出现。
  首屏复核结论为 ship；不包含加载后状态。自动检测对透明 file input 报警，
  另用实际文件选择器成功打开了普通话 MP4、双音轨 MKV、双语 MP4。
- 合成英语片 12 秒，使用集群模型首次预读约 3 秒；句尾 1.22、3.36、5.92 秒，
  对照停顿约 1.20、3.35、5.90 秒。换译文语言命中缓存。UI 验证按“月亮”
  找到英文字幕并跳转、恢复 3.600 秒位置、回看和点击单词、镜像与语音增强开关。
  清晰合成语音非长片连续说话基准；不将此数值作为任意文件的延迟承诺。
- 监听测试目录后加入一部新片和一个副本，自动发现新片并折叠副本。通过 UI
  批量索引测试片、提问和播放引用、保存重跑配方、生成带原片时间的章节。
  正例 “What is bright tonight?” 返回月亮原句；无关足球问题被拒答。
  竖版试片 720×1280，包含 H.264、AAC、mov_text，能在 Watch A 打开。
- 集群候选包以隔离目录运行。第一次多轨测试两条 AAC 实为相同数据，不能用来
  证明音轨切换。改用第一轨英文、第二轨普通话，UI 选择第二轨，保存 3.43 秒
  Moment，导出并重新预读得到“你好。”；成片有三条中英双语 mov_text 字幕。
  测试浏览器经端口转发连接集群服务，不宣称直接操作了远程原生窗口。
- 使用单独验证进程把 LunaFlux 配置入口指向同机转发的兼容图文服务，验证
  JSON 对话和 JPEG 请求均可往返。这只是接口互通验证，实际推理仍为 Qwen3-VL。

- 最终候选包在集群上通过签名验证，原生程序和编辑器 JS 与本地构建 SHA-256
  相同。新建独立目录重新索引，搜索 00:00:06 找回画面时间码；普通 Ask 对
  月亮问题返回引用原文，足球问题返回无证据。停止测试目录监听后再安装。

- 集群安装：`/Applications/Mooncast.app`，旧版本在该用户的
  `mooncast-intelligence.70gJfbA1/previous.bundle`。签名深度校验通过。
  已启动进程实际提供的 editor-f4yNXfkX.js 与本地资源哈希一致。安装后通过
  4312 服务的 Player，用新建合成片在 1× 速度、无旁挂字幕下分别测试一次：
  英语首句 / 中文译文在播放至 1.91 / 2.30 秒可见，普通话首句 / 英语译文
  在 1.05 / 1.27 秒可见。计时取浏览器第一次读到文字时的视频位置，不是单次
  推理耗时。预读普通话得到四句；Keep missing lines 进入 Transcript & cut。
  Library 的默认目录已显示，未替用户开启真实素材目录监听。

## MoonSuite 统一入口 · 2026-12-29

集群 Mac 使用 LunaFlux 的独立 MoonBit 服务 `cmd/local_inference`。
在 Mooncast 宿主设置 `MOONSUITE_LUNAFLUX_PORT=18730`，不接受浏览器传入的
服务器地址。按以下别名配置 LunaFlux：

| 别名 | 实际模型 | 本机端口 |
| --- | --- | --- |
| transcription | qwen3-asr-1.7b | 18731 |
| translation | index-translate-2b | 18732 |
| chat | mooncast-vision | 18733 |
| vision | mooncast-vision | 18733 |

ASR 使用 multipart，其余使用聊天接口。需要鉴权的独立后端可由宿主设置
`MOONSUITE_LUNAFLUX_HEADERS`，指向含 Bearer 请求头的私有文件。
新端口优先于旧配置，不复用旧图文服务的凭证。移除新端口后恢复原有
直连方式，旧的 `MOONCAST_LUNAFLUX_URL` 仍只覆盖图文，不能把它当成
上传音频的授权。显式选择 Whisper 时转写和逐词对齐仍用本地工具。

LunaFlux 负责入口和模型选择。Metal 运算仍由已有的 llama.cpp 进程执行；
权重仍在 Vectie。CUDA 使用独立实例的兼容接口，不接管 LunaNexa。
检查 `/readyz`，再比较操作前后 `/v1/models` 各别名的完成次数。
不能仅凭界面显示服务名称或端口健康判断已使用模型。
