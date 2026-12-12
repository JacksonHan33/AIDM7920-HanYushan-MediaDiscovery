# AIDM7920 · Mood Harbour 最终提交检查

核查日期：2026-12-11。学生 HanYushan 最新确认最终截止为 **2026-12-12 14:00（香港时间）**，覆盖此前12:00及旧计划11月日期。建议13:15前完成上传与回读，预留检查缓冲。

## 核查依据与边界

- 仓库工作计划：`docs/AIDM7920-HanYushan-WorkPlan-Phase1-2.docx` 第5节及附录；原生范围：`docs/superpowers/specs/2026-11-18-moodharbor-design.md`。
- 本地文件、Git 跟踪状态、实际测试和未签名 iOS 构建；用户已提供的真机使用反馈。
- GitHub connector 实时读取：`product/` 仅 `vibepick.html`、`moodflix.html`；Releases 返回空列表。这不是根据本地状态推测的。
- 此次未取得最新 Moodle Phase 2 提交页/修订版作业说明。因此不把报告500–700词、8分钟演示等尚未重新核验的细节当成已确认硬性要求。旧计划要求 MVP、真实使用证据、CI/CD、可供评审者访问的产品、两次编号发布、GitHub与Moodle报告一致。

## 已有可保留的成果

| 内容 | 实际证据 | 说明 |
|---|---|---|
| 原生 iPhone App | `product/ios/MoodCheck.xcodeproj` | 今日、影视、放松、记录四个入口，仍需整体验收 |
| 呼吸训练与反馈历史 | `ContentView.swift`、`Models.swift`、`tests/swift/main.swift` | 学生已实际运行并保存；模型测试通过，不等于完整UI测试 |
| Apple健康只读接入 | `HealthStatusView.swift`、entitlements、学生授权反馈 | 已配置与授权；不上传健康数据，不从心率或HRV诊断压力 |
| 电影库 | `films.json`、`data/phase2/` | 1,500条离线电影元数据；新增元数据没有补齐全部地区片源 |
| 游戏 | `DeskPlayView.swift`、`StickerSceneModel.swift`、`DecorScene.swift` | 海边书桌22件、街角花店18件、午后咖啡馆23件；三场景分别保存，素材均可操作；新版本仍需真机确认 |
| Phase1研究 | 31份问卷、原分析与`phase1-analytics`标签 | 保留原结果；支持媒体发现设计，不是本健康App的疗效实验 |

## 截止前必须收拢的工作（按优先级）

| 顺序 | 事项 | 当前缺口 | 完成标准 |
|---|---|---|---|
| 1 | 冻结提交范围、真机验收 | 最新游戏与整个流程没有最终验收记录 | 在手机运行情绪记录→呼吸→反馈→历史，电影筛选/收藏/链接，游戏选择/拖动/归位/放回/重置/重开；逐项记录实际结果和截图 |
| 2 | GitHub保存完整Phase2 | 本地iOS、测试、部分数据与文档未跟踪；远端没有iOS目录 | 检查文件、排除Xcode个人状态/构建缓存/密钥/健康数据后commit+push；从GitHub回读源文件；保持Phase1标签与老师访问权限 |
| 3 | CI/CD与发布验证 | 本地无`.github/workflows/`；仅手动构建 | 添加macOS上的Swift测试、目录检查、未签名iOS构建；push后检查实际绿色运行与日志；配置有版本的源码/构建证据发布流程。未签名.app不等于可供他人直接安装的App |
| 4 | 真实使用及修订证据 | `evaluation/`为空；反馈散在聊天里 | 整理本次真实反馈→根因→修正→复测；保存带日期的验收记录/脱敏截图/演示录像。若另有人实际试用，记录真实人数与任务结果，不补造问卷或有效性结果 |
| 5 | Phase2数据、编码表、论证 | 目录统计仍针对旧189部；研究登记列出的外部生理数据尚未分析；未找到独立编码表 | 对当前1,500条做可复现描述统计、语言归并/缺失/片源覆盖检查；编写变量含义、编码、单位、来源和缺失值规则；解释Phase1→Mood Harbour的范围变化及每个功能的证据。不能用旧问卷证明游戏或呼吸有疗效 |
| 6 | 最终报告、展示与评审访问 | 未找到Phase2最终报告/演示成片；旧README仍写旧产品和截止日 | 完成报告、参考文献、限制、AI使用/人工检查记录与自评；更新README/Xcode复现说明；录制核心流程。核对老师是否接受原生App的演示/安装形式，旧网页原型不能冒称新App |
| 7 | 两个编号Release与双渠道提交 | GitHub Releases目前为空 | 先发布真实可用版本，再发布经最终验收的提交版本；可沿用`v0.1-working`、`v0.2-submission`命名。按真实时间创建，不倒填历史；附最终报告，核对GitHub附件与Moodle上传文件一致；回读Moodle提交状态 |

## 今晚与明早的执行顺序

1. 先安装本次修正版，完成一次真机验收；只修会阻断演示/保存/操作的问题。
2. 将本地成果整理进入GitHub，补自动检查并实际运行；保留一份可复现工作版本。
3. 并行准备现有数据的统计/编码表与最终报告素材；整理真实使用反馈，不再招大规模新问卷。
4. 录演示、补README/自评/来源、制作最终报告与Release。
5. 回读仓库和提交附件；按最新14:00截止执行，建议13:15前完成上传。

## 可以延后且应如实写入限制

- 豆瓣接入：学生已明确暂缓，尚无可用授权接口。
- 全平台、全地区实时片源覆盖；特别是内地平台，不能把缺失数据写成不可观看。
- 除本轮已加入花店/咖啡馆外的更多游戏场景、独立watchOS App、云账号、在线推荐后端、商业化与长期疗效验证。
- WESAD/新生理数据研究可以作为后续工作；没有实际分析就不能声称已验证。

## 本轮具体修正与验证

- 用图像生成工具重画五件存在透视/朝向问题的素材：两组书、台灯、信封、桌面明信片。生产PNG：`product/ios/MoodCheck/SeasideDeskCorrections.png`，透明通道已检查；提示词与来源见`docs/seaside-art-corrections.md`。
- 坐标在同一模型内定义；上方暖色书与下方蓝色书接触，信封移到桌沿以内，桌面明信片改为俯视平放。旧自动归位坐标迁移到新构图；自由摆放坐标不自动改写。
- 已执行22物品保存/恢复/空状态/层级/托盘/旧坐标迁移检查、原桌面检查、App模型检查、Python目录测试，以及未签名iOS构建。离屏预览不等于真机截图，仍需学生在手机上检查。


## Delivery progress update — 2026-12-12

The tables above describe the original audit snapshot, not the latest repository state. Complete native iOS sources/assets/tests were pushed in5fc32b3. Eight reviewed non-health phone screenshots are now tracked in `evaluation/media/screenshots/`; the student's personal history screenshot and unedited silent recording remain in ignored local raw storage. The student separately confirmed BGM is audible in the app. Sampled media review does not mark every lifecycle test as independently passed.

CI and unsigned build-artifact delivery are now implemented and actually passed on GitHub: run48829872329, verified source f525d007eff521eaa64d8cd2957faa9d8c1f6b15, five Python tests, nine Swift suites,1,500-title/resource checks, unsigned Release build and45,347,979-byte artifact upload. The first ARM runner-capacity failure and the Intel correction remain documented. See `docs/ci-delivery.md` and `evaluation/ci-attempts.json`.

Remaining submission work: current1,500-title statistics/codebook/evidence-to-feature narrative, Phase2 report/README/references/AI-use/self-evaluation, reviewer access, numbered Releases and matching final submission attachments. No release, App Store deployment or Moodle submission is implied by CI success.

## Final integration update — 2026-12-12

The final six-page report,90-second privacy-minimized demonstration, reviewer guide and supporting delivery package are now prepared for student review. The current catalog audit/workbook/codebook are complete. Latest verified CI is run48927655599 for af372b7, with9Python tests and9Swift suites; the prior progress statements above are historical. The student confirms no new assignment requirements; the original instructor brief has not been independently located. Numbered Releases and Moodle final submission remain pending and must be read from the current submission checklist.
