import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 摇杆和按钮每帧都在写。放进会触发重建的状态里，场景组件会跟着整页刷新。
/// 所以意图是会话上的可变槽，画面文案才走 Riverpod。
enum ChibiEmote { none, wave, spin, cheer, look, crouch }

class PlayIntent {
  double moveX = 0;
  double moveY = 0;
  bool stickActive = false;
  int jumpSerial = 0;
  ChibiEmote emote = ChibiEmote.none;
  int emoteSerial = 0;

  void setStick(double x, double y) {
    moveX = x;
    moveY = y;
    stickActive = x.abs() + y.abs() > 0.02;
  }

  void jump() {
    jumpSerial += 1;
  }

  void play(ChibiEmote next) {
    emote = next;
    emoteSerial += 1;
  }
}

class SandboxSession {
  final PlayIntent intent = PlayIntent();
}

class SandboxStatus {
  const SandboxStatus({
    this.place = '绛霓巷',
    this.action = '铺面亮灯中',
    this.doorId,
    this.doorOpen = false,
    this.isReady = false,
    this.error,
    this.showHint = true,
  });

  final String place;
  final String action;
  final String? doorId;
  final bool doorOpen;
  final bool isReady;
  final String? error;
  final bool showHint;

  @override
  bool operator ==(Object other) {
    if (other is! SandboxStatus) {
      return false;
    }
    return place == other.place &&
        action == other.action &&
        doorId == other.doorId &&
        doorOpen == other.doorOpen &&
        isReady == other.isReady &&
        error == other.error &&
        showHint == other.showHint;
  }

  @override
  int get hashCode =>
      Object.hash(place, action, doorId, doorOpen, isReady, error, showHint);
}

class SandboxStatusNotifier extends AutoDisposeNotifier<SandboxStatus> {
  @override
  SandboxStatus build() {
    return const SandboxStatus();
  }

  void publish(SandboxStatus next) {
    if (next == state) {
      return;
    }
    state = next;
  }
}

final sandboxSessionProvider = Provider.autoDispose<SandboxSession>((Ref ref) {
  return SandboxSession();
});

final sandboxStatusProvider =
    NotifierProvider.autoDispose<SandboxStatusNotifier, SandboxStatus>(
      SandboxStatusNotifier.new,
    );
