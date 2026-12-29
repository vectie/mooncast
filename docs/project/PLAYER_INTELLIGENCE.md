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
