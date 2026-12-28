# Beacon Strait | Twin routes

## 灯塔盲区 · 双线巡航 · Godot 弹幕射击 · 中等

一道完整游戏开发题。brief/task.md 为题面。starter/project.godot 可独立启动，保留基础场景、输入与配置，玩法留给解题者。reference/project.godot 为可玩成品，规则在 reference/model.gd。根目录运行 python tools/student.py 可分离起始包。

Godot 4.4.1 标准版 GDScript，Windows 10，兼容渲染器。下载官方标准版，将控制台程序加入 PATH 并命名为 godot，或把 GODOT 环境变量指向该程序供 Python 脚本调用。无需 .NET、外部资源与联网。 解压根目录运行 godot --path reference，起始版为 godot --path starter，或导入后 F5。python verify.py 以 Python 3.12 标准库分别校验成品、故意改错的 R2 和未完成工程，只有第一组完整通过且另外两组能检出错误才算成功。

用方向键驾驶小艇，初始耐久 3。先避开横向预警区，再点三座信标射击，或用 Q 轮换瞄准、空格开火。首个光束在第 30 帧，之后每 180 帧扫过中线。灯塔按旋转角发射弹幕。弹体轨迹到艇心的最近距离不超过 5 算命中，介于 5 和 17 之间（含 17）只记一次擦边。命中扣 1 点，受损后 45 帧保护。点亮三座不同信标后从右上撤离。耐久耗尽或超时即败。胜利得 100 加剩余耐久的十倍及擦边数。常规航道 15 秒，险线 10 秒，险线要求全程无伤。分别保存两条路线的最好成绩。正式与无伤险线分别计最佳分。T 仅重试当前路线。R 重开正式，P 暂停和继续，T 重试。点回看事件逐条复核事件帧号。结束后普通动作不再改分。

首组光束到来前向上移动，依次瞄准三个信标。只亮两座时出口仍关闭。常规过关后险线记录为 0。无伤路线从第 0 步起向上走 24 帧，第 24、26、28 步射击，后两次先按 Q，第 25 步起右移，第 169 个逻辑帧完成。 距离 4、5、6 的独立接触样例实测命中 2 次。停在中线不动可复现失败。

实机固定 30 与 120 帧率分别绘制 110 和 440 帧，同一份输入推进 220 个规则步，每 10 步保存状态。两份输入、状态序列和结局完全一致，常规路线得 122 分。另将首个输入改错，动作组索引从 0 开始，首次变化定位为 0。 evidence/render-30.json、evidence/render-120.json 为实际双帧率记录。evidence/reference.json 保存每步判据、实值、顺序与反例。evidence/difference.json 可查首个差异。evidence/run.mp4 为 30 帧实机采样，evidence/changes.md 记录修改前后与 Agent 反馈。agent/play.md 和 rubric.csv 对应原始要求，每项 1 分，5 项全过且自动检查通过才合格。

## 实机复测

用可写的空目录设置环境变量 FRAMES 和 EVIDENCE，分别将 HZ 设为 30 和 120，以下是根目录实际命令与原始输出。脚本固定模拟帧率，不表示硬件跑分。

```text
$ godot --path reference --audio-driver Dummy --fixed-fps 30 --disable-vsync --script res://tests/film.gd
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 616.56 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3050 Laptop GPU

render 30 frames=110 steps=220 phase=won hp=2 points=122
$ godot --path reference --audio-driver Dummy --fixed-fps 120 --disable-vsync --script res://tests/film.gd
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 616.56 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3050 Laptop GPU

render 120 frames=440 steps=220 phase=won hp=2 points=122
```

![运行画面](evidence/active.png)

## 在解压根目录复核

```text
$ python verify.py
Windows 10.0.19045 AMD64 Python 3.12.16
$ godot --headless --path reference --script res://tests/run.gd
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org

checks=19 failed=0 first=none
exit 0
$ godot --headless --path reference --script res://tests/run.gd -- negative
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org

checks=19 failed=1 first=R2.boundary
exit 1
$ godot --headless --path starter --script res://tests/run.gd
Godot Engine v4.4.1.stable.official.49a5bc7b6 - https://godotengine.org

checks=19 failed=15 first=R5.pause
exit 1
Godot 15040 | reference, negative control and incomplete starter | PASS
```

[来源与授权](SOURCES.md)
