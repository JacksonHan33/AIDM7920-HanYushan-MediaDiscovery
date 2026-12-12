# AIDM7920 Phase2：原版作业要求核对

核对日期：2026-12-12。学生已明确确认：虽然原文件写COMM7660，但AIDM7920使用同一份要求。项目课程名仍为AIDM7920；截止时间按学生最新确认的2026-12-12 14:00香港时间，不改回文件中的11月19日。

原文件：`/Users/apple/Downloads/COMM7660_Assignment_One_中文翻译.html`。文件内嵌英文原页及中文翻译；已提取中文全文，并直接查看英文第6、7、24、26、28、32、33、34、35页核验关键要求。没有把原作业全文或英文图片重新上传到公开仓库。

当前仓库版本：`6687e9ddb13c6a146aee8152ae443adff8b90846`；原生源码/测试对应已通过CI的`af372b7e8ae78e1a71b6d358b6e1569b96d411be`。GitHub只读核查返回Releases为空；本地只有`phase1-analytics` tag。

## 结论

当前有真实App、执行过的CI/未签名编译、片库审计/编码表、学生反馈与修改、手机截图和备用演示。但**不能判定整份Phase2已合规完成**。此前“只剩编号Release和Moodle”的判断不完整，现据原文纠正。

## 逐项核对

| 原文要求及页码 | 当前状态 | 需要处理 |
|---|---|---|
| 真实可运行的媒体MVP；与Phase1连接（16、19–20） | 有电影发现核心任务、原生App与真实操作证据；有范围变更说明 | 清楚界定目标用户、完整媒体任务及从web到native的变化；不能用健康/造景替代媒体机会论证。 |
| 5–8名同意参与的成年人formative pilot；任务/完成/错误/反馈（28） | 目前只有学生本人使用与反馈；旧31份问卷测的是HTML概念 | **实质缺口**。不能用Phase1问卷、单人多次操作或模型测试替代。学生已表示不希望再招募；不能擅自招募。无法完成时需教师批准替代安排并准确披露。 |
| event dictionary、记录检查、合法usage export与summary（26–27、31） | 未定位到正式事件字典、pilot事件导出和attempt分母定义 | 本地记录功能和录屏不自动等于满足。新增定义按真实日期记录，不得倒填为旧pilot前冻结。 |
| 至少一次使用/失败验收驱动的meaningful revision，并重跑checks、重测受影响journey（28） | 有浮空、托盘、音乐、字体、电影会话等真实反馈和修订/模型检查 | **部分满足**；部分完整手机旅程复测尚无逐项记录，不能认定5–8人pilot已完成。 |
| CI加真正执行的自动部署到review environment（24–26） | CI run48927655599通过9 Python tests、9 Swift suites、资源检查与未签名Release编译 | **CI已证实，自动部署未证实**。上传未签名artifact不是部署可运行环境；Xcode源码运行不自动等价于课程自动部署要求。原生等价方案需可验证执行/必要时教师认可。历史Phase1 Pages不能代替当前App。 |
| 完整旅程/restart/recovery；本地及部署版本测试（24–25） | 有模型/资源检查和部分手机操作证据，没有完整部署版UI旅程记录 | **部分满足**。模型测试不能改称完整iPhone UI自动测试。 |
| 一次blocked-defect run与修复后通过（25–26） | 已记录ARM runner容量不足导致取消，测试未执行 | **不满足该证据类型**。基础设施失败不是产品缺陷被检查阻断；需真实无害缺陷→测试失败→修复通过的保存记录。 |
| 两个编号prototype Releases（28、31–32） | 只有准备好的release notes；GitHub Releases核查为空 | **未完成**。Phase1 analytical tag不算prototype Release；发布时使用真实版本/日期，不能倒填历史。每次release前学生批准（6）。 |
| tested restoration to earlier version（7、26、30） | 未找到实际恢复旧版后验证可用的记录 | **未证实满足**。有旧commit/写出git命令不等于测试过恢复。可在隔离副本中操作，不重写Phase1或覆盖用户数据。 |
| 五类可复用skill、项目instructions及真实调用证据（6–7、30） | 有全局skills与脚本，但项目无`.agents/skills/`、`.claude/skills/`或`AGENTS.md` | **项目归档缺口**。归档来源/版本/命令/输出/人工纠错；新建package按真实日期标记，不能假称之前调用过。 |
| Moodle报告500–700词；access block/refs/tables/figures不计；最多2个main表图；附录留GitHub（32） | 主文约608词，但现有PDF六页含截图和详细附录 | **词数大致符合，文件组织需改**。生成独立Moodle短报告，完整六页证据版留GitHub。 |
| APA7；12pt Times New Roman、黑字、1英寸边距、双倍行距、首行0.5英寸缩进（34） | 现PDF为Helvetica、彩色标题、约10pt正文、50pt边距、非双倍行距 | **不符合**；Moodle版需按原文重排并重新渲染检查。 |
| access block：title/name/student ID/phase/repo/fffchaobu邀请日期状态/release tag/full SHA；运行说明与backup demo（32–33） | 姓名/课程/运行指南/demo已有；学号、邀请日期、最终tag和full SHA不全 | **需补齐**。不得猜学号/倒填邀请日期。当前老师WRITE access已核验；最终提交full SHA不能用CI源码短SHA替代。 |
| 最终proceed/revise/pivot/stop决定；结合不确定性、资源和重新考虑条件（28、33–34） | 当前报告有局限与future work，缺明确最终决定/有界资源及触发条件 | **需补**；资源和条件是未来计划，不能写成观察结果。 |
| 相同报告附在Release与Moodle；full SHA；build/media/日志不能只依赖临时workflow下载（31–32） | 两份本地PDF字节相同、hash核验通过；未发布Release/未提交Moodle；build artifact有30天期限 | **准备了一部分，交付未完成**。发布后回下载比hash，保存必要的长期可访问构建/媒体/日志与真实提交回执。 |
| Moodle不上传源码archive、datasets、大视频或full package（34） | delivery里有39.8MB supporting ZIP，旧README称可选上传 | **纠正提交指引**：按原文该ZIP保留GitHub，Moodle交短报告，不能把大证据包一起上传。 |
| 8分钟个人presentation之后答问（34） | 当前有90秒无声backup录屏 | **不同要求**。原文未规定backup视频必须8分钟；另准备8分钟个人展示，能解释模型、不确定性、evidence-to-feature和失败/修改。 |
| README：两阶段review routes、目标用户/截止日/提交版本、复现及rollback说明（30–31） | 产品、Phase1、CI与运行入口已有；目标用户不清晰、pilot/rollback路径不足 | **需补索引与准确状态**。 |
| private repository，公开须获教师批准（3、26、31） | GitHub API确认`private=false`；未核验教师公开许可 | **待确认许可**。不擅自改visibility或撤销教师访问；私人健康/心情原始记录仍不得公开。 |
| 课程媒体平台及workflow/settings/job等生成记录（21–22） | 实际使用其他image generation、矢量logo与合成音乐 | **需核对等价工具是否获准**。准确归档实际来源/可用记录，不能伪造课程平台job ID。 |

## 处理顺序

1. 报告先改为合规的Moodle短版，补access block、Phase1链接、明确最终决定；详细附录与大ZIP留GitHub。
2. 整理已存在的反馈、测试、skills来源和执行证据，不虚构或倒填旧记录。
3. 真正执行并保存blocked-defect、恢复旧版、review deployment与smoke test；原生等价方案如需例外应取得教师认可。
4. 5–8人pilot是实质性缺口；无法完成则请求教师认可替代安排，不把“暂无证据”改写为“要求可选”。
5. 学生逐次批准发布，两次真实编号Release、相同报告附件、最后Moodle提交与回执核验。
6. 另准备8分钟个人展示与答问。

## 评分与事实边界

第35页Phase2三项各10分：functioning MVP/user-led revision、agentic skills/reproducibility、CI/CD/release quality。不能据本次核对可靠预测具体分数，也不能因为界面完善就忽略证据要求。

本次仅完成核对并保存本表；未修改App或现有PDF，未发布Release、未上传Moodle、未改变仓库公开性。Phase1已提交snapshot不重写；新审计/更正留在后续提交中。


## 五人反馈到件后的状态更新

学生随后提供`User1.docx`并确认五位均实际操作App、满18岁且自愿同意；User2原17岁/高二描述更正为18岁/高三，原文件未改。此前“只有学生本人反馈”的状态已由此更新。去标识摘要见`evaluation/pilot-review/`。学生又确认五位的使用时间均在2026年12月8日至11日期间；这是整体日期范围，未分配个人具体日期。但逐任务完成/帮助/错误记录、精确安装版本与修改后复测尚不齐全，不能将收到五份意见自动等同于全部pilot/revision要求通过。


## Closeout correction — 12 December 2026

Later evidence supersedes the initial rows saying no adult feedback or no revision/retest existed: five adults supplied hands-on qualitative feedback during December8–11, and one returning user retested1.0.1(build2) on December12. The agreed single revision/retest is closed with partial improvement. Individual task rates/build identities remain limited. The student has stopped feature additions and new test rounds. Earlier suggestions to execute additional checks are historical recommendations, not current instructions. Deployment/blocked-defect/restoration evidence remains unverified and must be disclosed. See delivery-closeout.md.
