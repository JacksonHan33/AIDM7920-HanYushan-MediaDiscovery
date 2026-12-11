# Mood Harbour · 清透海岸界面与品牌

2026-12-11。HanYushan表示整体界面与操作生硬、App缺少Logo，并选择“浅蓝白、柔和渐变、轻盈卡片”。本轮在现有SwiftUI项目内完成设计和操作调整。

## 已落地的变化

- **今日**：品牌标识与浅蓝海湾页头；紧凑的心情/压力选择；清楚的呼吸、影视、造景入口。开始状态仅随完成的呼吸记录保存，不把默认心情当成新研究记录。
- **呼吸空间**：独立sheet，准备/开始/暂停/继续/完成/保存状态分明。动画按真实经过时间连续起伏；暂停/后台保持进度；完成才可保存，关闭未保存练习需确认。写入成功后退出并显示“已保存到心情轨迹”；失败留在练习页并提示。
- **影视**：结果前置、快捷筛选、Apply-only草稿筛选面板、紧凑海报卡片、独立详情页、收藏反馈。保留5部起步、再显示5部、收藏存储key与全部原筛选逻辑。1499条海报路径来自真实归档，不是重新抓取；海报在线加载，缺失/离线显示占位。TMDB/JustWatch来源与片源时效限制在详情/来源说明内保留。
- **记录**：卡片展示真实保存的次数、时长和练习前/记录时自评压力；保留`moodharbor-history.json`原路径与数据schema，不把变化解释为疗效。
- **身体状态**：改为用户主动打开的独立页面，授权/刷新仍由按钮触发；健康读取范围不变。
- **放松**：仅调整场景列表外观；已接受的游戏画面、坐标、拖放、保存和BGM保持。
- **手感**：卡片/按钮按压反馈，心情/活动切换轻触反馈，收藏和保存成功反馈；遵循Reduce Motion，沿用原生导航和Tab栏。

## Logo与文件

- 图案：浅蓝海湾、白色流线、暖色日出；无文字、小尺寸可识别。
- 母版：`docs/brand/MoodHarbour-logo-master.png`（1254×1254RGB）。
- iOS图标：`product/ios/MoodCheck/Assets.xcassets/AppIcon.appiconset/AppIcon.png`（1024×1024RGB，无alpha）。
- 应用内标识：`product/ios/MoodCheck/Assets.xcassets/HarbourMark.imageset/HarbourMark.png`。
- 使用内置图像生成工具创作母版；仅用系统`sips`做iOS要求的尺寸标准化，没有声称为手绘或已注册商标。

生成提示词：

> Use case: logo-brand. Design ONE polished iOS app icon for Mood Harbour, a personal daily pause / wellbeing / media relaxation app. User chose CLEAR COASTAL: light blue and white, airy, soft gradients, sunny and warm. Exact asset:1024x1024 SQUARE full-bleed opaque image; DO NOT draw a rounded-square outer mask, phone mockup, frame, border, text, initials, or multiple options. Main symbol: two smooth flowing WHITE ribbons shaped like sheltered harbor waves, their negative space suggests a softly cupped open bay, with a small warm apricot rising sun nestled above the wave inside the shelter. Symbol must be beautifully balanced, SIMPLE, centered, iconic and unmistakable at60px. Use a luminous gentle sky-blue background (#73B9E3 into #B8DFEF), white sculptural wave strokes with very subtle matte depth, small golden-peach sun (#FFD39C) providing warm accent. Contemporary premium iOS visual identity, calm optimistic daylight, graceful organic curves. No anchor, no lighthouse, no hearts, no medical cross, no face, no rainbow, no dark navy block, no purple/nighttime mood, no busy scene, no realistic ocean photo. Keep clear optical margins approx18%. Soft minimal material treatment, restrained highlights, not glossy plastic. Produce only the final icon art on opaque square canvas.

## 构建与验证

- 新计时模型红→绿：真实经过时间、平滑相位、暂停/继续、结束后不重启、重置；旧SessionRecord仍可解码。
- 既有App模型、三场景保存/归位/层板接触、音乐策略/AVFoundation解码与五项Python测试通过。1500条唯一影片与海报路径逐条对照归档；图标1024RGB与资源配置检查通过。
- 独立代码审查未发现重要状态/保存/导航问题。
- 命令行资源编译因代理环境CoreSimulator XPC连接失败未通过；改用本机Xcode的Run，观察到构建后 **Running MoodCheck on 33的iPhone 15 Pro**。实际产物Info.plist确认`Mood Harbour`、`CFBundleIconName=AppIcon`，含Assets.car。证据见`evaluation/coastal-ui-build-verification.json`。
- 本轮没有取得实际iPhone界面截图，不能把生成的Logo或其他设计预览当成UI截图。手机布局、触感、可访问性大字体与完整最终验收仍待学生检查。
- 未commit/push/release。造景小游戏已按用户指示视为完成，本轮不再扩大游戏范围。
