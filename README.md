# Flutter Scene Demo · JiangniAlley Showcase

用最新 [`flutter_scene` 0.24.6](https://pub.dev/packages/flutter_scene) 展示 `assets/JiangniAlley_Showcase.glb`。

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

- 运行时 `Node.fromGlbAsset` 加载巷子场景
- `PerspectiveCamera.framing` + 环绕视角
- `ResourceGroup` + `loadingBuilder` + `warmUp`

后续可再执行 `dart run flutter_scene:init`，把 `.glb` 预编译成 `.fsceneb` 加快冷启动。
