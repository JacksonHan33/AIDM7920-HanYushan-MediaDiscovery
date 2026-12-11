# 造景背景音乐

2026-12-11，按 HanYushan 要求增加场景 BGM 与用户开关。

## 使用方式

- 造景页面右上角“音乐关 / 音乐开”直接切换；右侧菜单也有“背景音乐”开关。
- 首次默认关闭，用户选择通过 `moodHarbour.decorMusicEnabled` 持久保存，三个场景共享此偏好。
- 开启后以18%播放器音量、0.7秒淡入循环播放；实际响度同时受系统音量影响。
- 使用 `.ambient`，遵循设备静音模式，并与其他音频混音；不请求麦克风权限。
- 离开造景页、切换到其他Tab或App进入非活跃/后台时停止；再次进入时，仅在用户偏好为开启时恢复。
- 系统音频中断时停止，仅在系统允许恢复且页面可见/App活跃时恢复；耳机断开时关闭开关，避免突然外放。

## 配乐与来源

| 场景 | 名称 / 文件（`product/ios/MoodCheck/`） | 风格 | 长度 / 速度 |
|---|---|---|---|
| 海边书桌 | 晴日海风 / MusicSeaside.wav | 原声吉他旋律、钢琴伴奏，C大调 |38.40秒 /100BPM |
| 街角花店 | 花店好天气 / MusicFlowerShop.wav | 钢琴、钢弦吉他和轻打击，D大调 |36.92秒 /104BPM |
| 午后咖啡馆 | 阳光拿铁 / MusicCafe.wav | 钢琴、尼龙吉他和轻节奏，F大调 |38.40秒 /100BPM |

2026-12-11学生反馈第一版“阴间、不温馨阳光”，因此已替换为第二版 `sunny-major-acoustic-v2`。旋律与编配为本项目原创，使用本机macOS General MIDI DLS音色库中的钢琴、原声吉他及轻打击采样离线渲染；不是本项目自行录制的真人演奏，也不是下载的现成歌曲。音色库及分离的采样没有复制进项目，只保存最终混音文件。`scripts/dls_sampler.py` 读取本机音色库，`scripts/generate_scene_music.py` 定义乐谱与混音；需要macOS已有该音色库及NumPy，命令仍为 `python3 scripts/generate_scene_music.py`。

音频采用22.05kHz、16-bit双声道PCM WAV。第二版采用清楚的全大三和弦、较短的发音与100–104BPM节奏，移除第一版的纯正弦/FM音色、长尾铺底、回声和低八度低音。尾音折回循环开头；峰值约0.68、RMS约0.095–0.120，接缝差值不超过0.000153。文件SHA256、时长等记录于 `analysis/results/scene_music_manifest.json`。系统AudioUnit采样器在当前环境不可用，故通过可复现的PCM采样读取器离线渲染，而非依赖实时音频设备。

8秒试听：`docs/previews/scene-music-sunny-preview.wav`。听感是否达到“温馨阳光”仍需由学生实际试听判断；技术测试不等于审美验收。

## 验证与仍需确认

- `tests/desk/music_checks.swift`：默认播放资格的16种状态组合、场景对应关系、未知场景不映射其他音乐。
- `tests/desk/music_decode_checks.swift`：三首均通过AVFoundation读取/解码，时长/声道/采样率正确。
- `tests/test_scene_music.py`：文件哈希、三曲独立、可读PCM、非静音、不削波、立体声、循环边界差值检查。
- 既有场景保存/归位/层板接触/模型测试及四个Python测试通过；未签名iOS编译通过，三首WAV包含在App内。
- 未声称已在iPhone实际听音。更新安装后需确认开关记忆、场景切换、退出/后台停止、耳机断开和中断恢复的真实设备行为与主观听感。
