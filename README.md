# Flutter Scene Demo · 绛霓巷

用 [`flutter_scene` 0.24.6](https://pub.dev/packages/flutter_scene) 校验绛霓巷商业资产包。默认加载 `assets/alley_runtime.glb`（前进 **−Z**）。旧的 `assets/JiangniAlley_Showcase.glb`（前进 +X）仍保留，可在界面里切换。

命名、动画、广告位与已知限制见 [docs/ASSET_NOTES.md](docs/ASSET_NOTES.md)。夜景 / 黄昏 EXR 只作 IBL，不在本仓库。

当前提交的体积（默认外观是粉墙暮色 `soft_evening` v2）：

| 文件 | 字节 |
|---|---:|
| `assets/alley_runtime.glb` | 8,573,976（约 8.18 MB） |
| `assets/alley_preview.glb` | 7,274,112（约 6.94 MB） |
| `assets/collision_only.glb` | 16,552 |
| `assets/alley_hero.glb` | 38,313,756（约 36.54 MB，粉墙暮色 v2） |

## 环境

本项目需要 **Flutter >= 3.47**。本地已准备 SDK：

```text
/Users/work/flutter3.8/sdks/flutter-3.50.1
```

加载环境：

```bash
source tool/env.sh
```

`pub get` 请使用官方源（国内镜像对 `scene 0.4.2` 偶发解析失败）：

```bash
export PUB_HOSTED_URL=https://pub.dev
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
flutter pub get
```

## 运行

```bash
source tool/env.sh
export PUB_HOSTED_URL=https://pub.dev

# iOS / Android（必须开 Flutter GPU）
flutter run --enable-flutter-gpu

# Web（无需 GPU flag）
flutter run -d chrome
```

工程内已永久开启：

- iOS：`FLTEnableFlutterGPU = true`
- Android：`EnableFlutterGPU = true`

## 当前实现

打开应用就是沙箱：程序化的红帽衫男孩站在巷口，对着镜头。左摇杆走动（推满会跑），右边可以跳、二段跳、挥手、转圈、欢呼、张望、蹲下。单指绕着看，双指拉远近。走近南门或北门会出现开门。左上角「资产校验」仍是原来的检查页。

角色没有单独的绑定 glb，按概念图用圆润图元搭：大头、蓬松黑发、粗框眼镜、红帽衫、手插口袋。胸口只留一块白徽章。巷子 glb 是美术做好的网格，代码这边只加载和摆放，不改模型文件。

- 默认 `Node.fromGlbAsset('assets/alley_runtime.glb')`。资产校验页可改 Hero、预览、碰撞或旧 Showcase
- 商业包按 `Spawn_Camera_Start` 所在的一侧取景，再 `frame` 看全巷。导入根会镜像 glTF 的 Z，azimuth `0` 沿引擎 +Z，对应资产里的 −Z
- 加载后播放 `Lantern_Sway_Loop`、`Cloth_Awning_Loop`、`Neon_Pulse_Loop`
- 南门 / 北门按钮播放 `Door_S_01_Open` / `Close`、`Door_N_01_Open` / `Close`（1.25s，铰链在左门框，向内 −95°）
- `ResourceGroup` + `loadingBuilder` + `warmUp`

后续可再执行 `dart run flutter_scene:init`，把 `.glb` 预编译成 `.fsceneb` 加快冷启动。
