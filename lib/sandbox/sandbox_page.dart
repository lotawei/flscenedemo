import 'dart:math' as math;

// material_ui 尚未随当前 SDK 提供，继续使用 Flutter Material。
// ignore: deprecated_member_use
import 'package:flutter/material.dart' hide Animation;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'alley_ambience.dart';
import 'chibi_avatar.dart';
import 'chibi_puppet.dart';
import 'sandbox_hud.dart';
import 'sandbox_providers.dart';
import 'street_limits.dart';

/// 打开就能逛的沙箱。
/// 会话和文案在 sandbox_providers，巷道范围在 street_limits，
/// 角色网格在 chibi_avatar，姿势在 chibi_puppet，触控在 sandbox_hud。
class SandboxPage extends ConsumerStatefulWidget {
  const SandboxPage({super.key, this.onOpenInspector});

  final void Function(BuildContext context)? onOpenInspector;

  @override
  ConsumerState<SandboxPage> createState() => _SandboxPageState();
}

class _SpotSpec {
  const _SpotSpec(this.nodeName, this.id, this.label, this.isDoor);

  final String nodeName;
  final String id;
  final String label;
  final bool isDoor;
}

class _SandboxPageState extends ConsumerState<SandboxPage> {
  static const List<_SpotSpec> _spotSpecs = <_SpotSpec>[
    _SpotSpec('Trigger_Door_S_01', 'Door_S_01', '南边铺门', true),
    _SpotSpec('Trigger_Door_N_01', 'Door_N_01', '北边铺门', true),
    _SpotSpec('POI_ArchGate', 'POI_ArchGate', '门楼', false),
    _SpotSpec('POI_LanternStreet', 'POI_LanternStreet', '灯笼底下', false),
    _SpotSpec('POI_WineShop', 'POI_WineShop', '晓风酒馆', false),
    _SpotSpec('POI_WindowGlow', 'POI_WindowGlow', '烧烤店窗', false),
  ];

  Scene? _scene;
  String? _bootError;
  final Node _cameraNode = Node(name: 'play_camera');
  final Set<LogicalKeyboardKey> _keys = <LogicalKeyboardKey>{};
  final Map<String, AnimationClip> _doorClips = <String, AnimationClip>{};
  final Set<String> _openDoors = <String>{};
  late final CameraComponent _cameraComponent;
  late final FollowCameraController _follow;
  late ResourceGroup _loading;
  late Future<Node> _modelFuture;
  Node? _model;
  ChibiPuppet? _puppet;
  SandboxSession? _session;
  String _place = '巷口';
  String _action = '站着';
  String? _nearDoor;
  String? _error;
  bool _isReady = false;
  bool _showHint = true;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    try {
      final Scene scene = Scene();
      _cameraComponent = CameraComponent(
        projection: PerspectiveProjection(far: 800),
        activateOnMount: true,
      );
      _follow = FollowCameraController(
        distance: 3.15,
        lookHeight: 0.92,
        yaw: 0.35,
        pitch: 0.16,
        minPitch: -0.08,
        maxPitch: 1.05,
        minDistance: 2.2,
        maxDistance: 8.5,
        rotateSpeed: math.pi * 0.85,
        smoothing: 0.14,
      );
      _cameraNode
        ..addComponent(_cameraComponent)
        ..addComponent(_follow);
      _loading = ResourceGroup();
      _modelFuture = _loading.add(Node.fromGlbAsset(alleyRuntimeAssetPath));
      _scene = scene;
    } catch (error) {
      debugPrint('场景创建失败: $error');
      _scene = null;
      _bootError = error.toString();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
      _executeLoad();
    });
  }

  Future<void> _executeLoad({bool restart = false}) async {
    final int generation = ++_loadGeneration;
    if (restart) {
      _model?.detach();
      _puppet?.rig.root.detach();
      _puppet = null;
      _model = null;
      _doorClips.clear();
      _openDoors.clear();
      final ResourceGroup loading = ResourceGroup();
      _modelFuture = loading.add(Node.fromGlbAsset(alleyRuntimeAssetPath));
      _loading = loading;
      _isReady = false;
      _error = null;
      _publish();
    }
    final Scene? scene = _scene;
    if (scene == null) {
      return;
    }
    try {
      await Scene.initializeStaticResources();
      final Node model = await _modelFuture;
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      scene.add(model);
      _model = model;
      final int loops = executePlayAlleyLoops(model);
      final vm.Vector3 spawn = _readSpawn(model);
      final StreetLimits limits = _limitsFor(model, spawn);
      final ChibiRig rig = buildChibiRig();
      final SandboxSession session = ref.read(sandboxSessionProvider);
      final double introYaw = _follow.yaw + math.pi;
      final ChibiPuppet puppet = ChibiPuppet(
        rig: rig,
        intent: session.intent,
        limits: limits,
        spots: _spotsFor(model),
        spawn: spawn,
        camera: _follow,
        introYaw: introYaw,
        onReport: _handleReport,
      );
      rig.root.addComponent(puppet);
      scene.add(rig.root);
      _puppet = puppet;
      _session = session;
      _follow.followTarget = rig.root;
      if (_cameraNode.parent == null) {
        scene.add(_cameraNode);
      }
      debugPrint(
        '沙箱就绪 循环=$loops 出生=(${spawn.x.toStringAsFixed(2)}, '
        '${spawn.y.toStringAsFixed(2)}, ${spawn.z.toStringAsFixed(2)}) '
        '路宽=${limits.minX.toStringAsFixed(1)}..${limits.maxX.toStringAsFixed(1)} '
        '纵深=${limits.minZ.toStringAsFixed(1)}..${limits.maxZ.toStringAsFixed(1)}',
      );
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      _isReady = true;
      _error = null;
      _place = '巷口';
      _action = '站着';
      _publish();
    } catch (error, stackTrace) {
      debugPrint('沙箱加载失败: $error\n$stackTrace');
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      _isReady = false;
      _error = error.toString();
      _publish();
    }
  }

  vm.Vector3 _readSpawn(Node model) {
    final Node? spawn = model.getChildByName('Spawn_Player');
    if (spawn == null) {
      return vm.Vector3(2.75, -3.22, -8.8);
    }
    return spawn.globalTransform.getTranslation().clone();
  }

  StreetLimits _limitsFor(Node model, vm.Vector3 spawn) {
    final Node? bounds = model.getChildByName('Bounds_Scene');
    if (bounds == null) {
      return deriveStreetLimits(block: null, spawn: spawn);
    }
    final vm.Vector3 half = positiveScaleOf(bounds.localTransform);
    if (half.x < 0.5 && half.z < 0.5) {
      return deriveStreetLimits(block: null, spawn: spawn);
    }
    final vm.Aabb3 block = worldBoxFromHalfExtents(
      bounds.globalTransform,
      half,
    );
    debugPrint('Bounds_Scene 半长=$half 世界=${block.min}..${block.max}');
    return deriveStreetLimits(block: block, spawn: spawn);
  }

  List<StreetSpot> _spotsFor(Node model) {
    final List<StreetSpot> spots = <StreetSpot>[];
    for (final _SpotSpec spec in _spotSpecs) {
      final Node? node = model.getChildByName(spec.nodeName);
      if (node == null) {
        continue;
      }
      spots.add(
        StreetSpot(
          id: spec.id,
          position: node.globalTransform.getTranslation().clone(),
          label: spec.label,
          isDoor: spec.isDoor,
        ),
      );
    }
    return spots;
  }

  void _handleReport(String place, String action, String? doorId) {
    final bool showHint = action == '站着' ? _showHint : false;
    if (place == _place &&
        action == _action &&
        doorId == _nearDoor &&
        showHint == _showHint) {
      return;
    }
    _place = place;
    _action = action;
    _nearDoor = doorId;
    _showHint = showHint;
    WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
      if (!mounted) {
        return;
      }
      _publish();
    });
  }

  void _publish() {
    ref
        .read(sandboxStatusProvider.notifier)
        .publish(
          SandboxStatus(
            place: _place,
            action: _action,
            doorId: _nearDoor,
            doorOpen: _nearDoor != null && _openDoors.contains(_nearDoor),
            isReady: _isReady,
            error: _error,
            showHint: _showHint,
          ),
        );
  }

  void _onStick(double x, double y) {
    final SandboxSession? session = _session;
    if (session == null) {
      return;
    }
    if (x.abs() + y.abs() > 0.02) {
      session.intent.setStick(x, y);
      return;
    }
    session.intent.stickActive = false;
    _applyKeyboardMove(session);
  }

  void _applyKeyboardMove(SandboxSession session) {
    if (session.intent.stickActive) {
      return;
    }
    double x = 0;
    double y = 0;
    if (_held(LogicalKeyboardKey.keyA, LogicalKeyboardKey.arrowLeft)) {
      x -= 1;
    }
    if (_held(LogicalKeyboardKey.keyD, LogicalKeyboardKey.arrowRight)) {
      x += 1;
    }
    if (_held(LogicalKeyboardKey.keyW, LogicalKeyboardKey.arrowUp)) {
      y += 1;
    }
    if (_held(LogicalKeyboardKey.keyS, LogicalKeyboardKey.arrowDown)) {
      y -= 1;
    }
    session.intent.moveX = x;
    session.intent.moveY = y;
  }

  bool _held(LogicalKeyboardKey first, LogicalKeyboardKey second) {
    return _keys.contains(first) || _keys.contains(second);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final SandboxSession? session = _session;
    if (session == null || !_isReady) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (event is KeyDownEvent && _playKey(session, key)) {
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent && _isMoveKey(key)) {
      _keys.add(key);
      _applyKeyboardMove(session);
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent && _keys.remove(key)) {
      _applyKeyboardMove(session);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  bool _playKey(SandboxSession session, LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.keyJ) {
      session.intent.jump();
      return true;
    }
    if (key == LogicalKeyboardKey.keyF) {
      session.intent.play(ChibiEmote.wave);
      return true;
    }
    if (key == LogicalKeyboardKey.keyQ) {
      session.intent.play(ChibiEmote.spin);
      return true;
    }
    if (key == LogicalKeyboardKey.keyE) {
      session.intent.play(ChibiEmote.cheer);
      return true;
    }
    if (key == LogicalKeyboardKey.keyR) {
      session.intent.play(ChibiEmote.look);
      return true;
    }
    if (key == LogicalKeyboardKey.keyC) {
      session.intent.play(ChibiEmote.crouch);
      return true;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.keyG) {
      _executeToggleDoor();
      return true;
    }
    return false;
  }

  bool _isMoveKey(LogicalKeyboardKey key) {
    return key == LogicalKeyboardKey.keyW ||
        key == LogicalKeyboardKey.keyA ||
        key == LogicalKeyboardKey.keyS ||
        key == LogicalKeyboardKey.keyD ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight;
  }

  void _executeToggleDoor() {
    final String? doorName = _nearDoor;
    final Node? model = _model;
    if (doorName == null || model == null) {
      return;
    }
    final bool isOpen = _openDoors.contains(doorName);
    final String clipName = isOpen ? '${doorName}_Close' : '${doorName}_Open';
    final Animation? animation = model.findAnimationByName(clipName);
    final Node? door = model.getChildByName(doorName);
    if (animation == null || door == null) {
      debugPrint('无法播放 $clipName');
      return;
    }
    final AnimationClip? previous = _doorClips.remove(doorName);
    if (previous != null) {
      door.removeAnimationClip(previous);
    }
    try {
      _doorClips[doorName] = door.createAnimationClip(animation)..play();
    } catch (error) {
      debugPrint('播放 $clipName 失败: $error');
      return;
    }
    if (isOpen) {
      _openDoors.remove(doorName);
    } else {
      _openDoors.add(doorName);
    }
    _publish();
  }

  void _faceMe() {
    _puppet?.faceYaw(_follow.yaw + math.pi);
  }

  void _respawn() {
    _puppet?.respawn();
  }

  void _openInspector() {
    widget.onOpenInspector?.call(context);
  }

  Widget _buildLoading(BuildContext context, double progress) {
    final double percentValue = (progress * 100).clamp(0, 100).toDouble();
    final String percent = progress <= 0
        ? ''
        : ' ${percentValue.toStringAsFixed(0)}%';
    return ColoredBox(
      color: const Color(0xFF12080C),
      child: Center(
        child: SizedBox(
          width: 240,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '绛霓巷',
                style: TextStyle(
                  color: Color(0xFFF7F1EA),
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '他在巷口等你$percent',
                style: const TextStyle(color: Color(0xFFF0C2B4), fontSize: 14),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress <= 0 ? null : progress.clamp(0, 1).toDouble(),
                  minHeight: 4,
                  backgroundColor: const Color(0x33F7F1EA),
                  color: const Color(0xFFD6453A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message, {required bool canRetry}) {
    return ColoredBox(
      color: const Color(0xFF12080C),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '巷子没能亮起来',
                style: TextStyle(
                  color: Color(0xFFF7F1EA),
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xCCF7F1EA), height: 1.4),
              ),
              const SizedBox(height: 18),
              if (canRetry)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFD6453A),
                    foregroundColor: const Color(0xFFF7F1EA),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () => _executeLoad(restart: true),
                  child: const Text('再试一次'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SandboxStatus status = ref.watch(sandboxStatusProvider);
    ref.watch(sandboxSessionProvider);
    final String? bootError = _bootError;
    final Scene? scene = _scene;
    if (bootError != null || scene == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF12080C),
        body: _buildError(
          bootError ?? '这台设备没有 Flutter GPU，巷子开不了',
          canRetry: false,
        ),
      );
    }
    final String? error = status.error;
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: const Color(0xFF12080C),
        body: error != null
            ? _buildError(error, canRetry: true)
            : Stack(
                fit: StackFit.expand,
                children: [
                  CameraControls(
                    controller: _follow,
                    child: SceneView(
                      scene,
                      loading: _loading,
                      warmUp: true,
                      loadingBuilder: _buildLoading,
                    ),
                  ),
                  if (status.isReady)
                    SandboxHud(
                      status: status,
                      onStick: _onStick,
                      onJump: () => _session?.intent.jump(),
                      onEmote: (ChibiEmote emote) =>
                          _session?.intent.play(emote),
                      onToggleDoor: _executeToggleDoor,
                      onFaceMe: _faceMe,
                      onRespawn: _respawn,
                      onOpenInspector: _openInspector,
                    ),
                ],
              ),
      ),
    );
  }
}
