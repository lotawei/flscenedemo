#!/usr/bin/env bash
# 本项目固定使用本地 Flutter 3.50.1（满足 flutter_scene >=3.47）
export PATH="/Users/work/flutter3.8/sdks/flutter-3.50.1/bin:$PATH"
export FLUTTER_STORAGE_BASE_URL="${FLUTTER_STORAGE_BASE_URL:-https://storage.flutter-io.cn}"
export PUB_HOSTED_URL="${PUB_HOSTED_URL:-https://pub.flutter-io.cn}"
flutter --version
