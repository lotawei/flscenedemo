import 'dart:math' as math;

// material_ui 尚未随当前 SDK 提供，继续使用 Flutter Material。
// ignore: deprecated_member_use
import 'package:flutter/material.dart' hide Animation;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlSceneDemoApp());
}

class FlSceneDemoApp extends StatelessWidget {
  const FlSceneDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '绛霓巷',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F6F5B),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ShowcasePage(),
    );
  }
}

class ShowcasePage extends StatefulWidget {
  const ShowcasePage({super.key});

  /// 商业包默认档。Hero / Preview / Collision 与旧 Showcase 只作切换。
  static const String defaultAssetPath = 'assets/alley_runtime.glb';

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _PackAsset {
  const _PackAsset({
    required this.label,
    required this.path,
    required this.looksAlongNegativeZ,
  });

  final String label;
  final String path;

  /// Hero / Runtime / Preview / Collision 在 glb 里巷子前进方向是 −Z。
  /// 旧 Showcase 仍是 +X。导入根节点会把 glTF 的 Z 镜像到引擎空间。
  final bool looksAlongNegativeZ;
}

class _ShowcasePageState extends State<ShowcasePage> {
  // 灯笼 / 棚布挂在各自的宿主节点上，避免同一个 AnimationPlayer
  // 把互不重叠的片段权重归一化到 1/N。霓虹留在 Alley_Root：
  // 材质指针绑在门楼和铺面网格上。
  // Neon_Pulse_Loop 写 emissiveStrength（KHR_animation_pointer），
  // 同时写 Neon_Pulse_Driver.translation.z（0–1）。0.24.6 会导入前者；
  // 指针被跳过时，驱动节点的 z 仍是回退标量。
  // 门片段是 1.25s 单向：Door_S_01_Open/Close、Door_N_01_Open/Close，
  // 铰链在左门框，向内 −95°。挂在门节点自己的播放器上。
  static const List<String> _loopClipNames = <String>[
    'Lantern_Sway_Loop',
    'Cloth_Awning_Loop',
    'Neon_Pulse_Loop',
  ];
  static const List<String> _doorNames = <String>['Door_S_01', 'Door_N_01'];
  static const List<_PackAsset> _packAssets = <_PackAsset>[
    _PackAsset(
      label: '运行时',
      path: ShowcasePage.defaultAssetPath,
      looksAlongNegativeZ: true,
    ),
    _PackAsset(
      label: 'Hero',
      path: 'assets/alley_hero.glb',
      looksAlongNegativeZ: true,
    ),
    _PackAsset(
      label: '预览',
      path: 'assets/alley_preview.glb',
      looksAlongNegativeZ: true,
    ),
    _PackAsset(
      label: '碰撞',
      path: 'assets/collision_only.glb',
      looksAlongNegativeZ: true,
    ),
    _PackAsset(
      label: '旧展示',
      path: 'assets/JiangniAlley_Showcase.glb',
      looksAlongNegativeZ: false,
    ),
  ];

  final Scene _scene = Scene();
  final Node _cameraNode = Node(name: 'inspect_camera');
  late final CameraComponent _cameraComponent;
  late OrbitCameraController _orbitController;
  ResourceGroup _loading = ResourceGroup();
  _PackAsset _activeAsset = _packAssets.first;
  Node? _model;
  vm.Aabb3? _modelBounds;
  final Map<String, AnimationClip> _doorClips = <String, AnimationClip>{};
  final Set<String> _openDoors = <String>{};
  String? _errorMessage;
  String? _selectedNodeName;
  bool _isReady = false;
  bool _hasDoorClips = false;
  int _loopClipCount = 0;
  int _overlapCount = 0;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _cameraComponent = CameraComponent(
      projection: PerspectiveProjection(far: 5000),
      activateOnMount: true,
    );
    _orbitController = _createOrbitController(azimuth: 0);
    _cameraNode
      ..addComponent(_cameraComponent)
      ..addComponent(_orbitController);
    _executeLoadScene(_activeAsset);
  }

  OrbitCameraController _createOrbitController({
    required double azimuth,
    vm.Vector3? target,
    double distance = 12,
  }) {
    return OrbitCameraController(
      target: target,
      distance: distance,
      azimuth: azimuth,
      polar: 0.35,
      minDistance: 0.3,
      maxDistance: 400,
      rotateSpeed: math.pi,
      dollySpeed: 0.2,
      panSpeed: 1.2,
      smoothing: 0.1,
    );
  }

  Future<void> _executeLoadScene(_PackAsset asset) async {
    final int generation = ++_loadGeneration;
    _model?.detach();
    _model = null;
    _doorClips.clear();
    _openDoors.clear();
    final ResourceGroup loading = ResourceGroup();
    final Future<Node> modelFuture = loading.add(Node.fromGlbAsset(asset.path));
    if (!mounted) {
      return;
    }
    setState(() {
      _activeAsset = asset;
      _loading = loading;
      _errorMessage = null;
      _isReady = false;
      _hasDoorClips = false;
      _loopClipCount = 0;
      _selectedNodeName = null;
      _overlapCount = 0;
    });
    try {
      await Scene.initializeStaticResources();
      final Node model = await modelFuture;
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      _scene.add(model);
      _model = model;
      if (_cameraNode.parent == null) {
        _scene.add(_cameraNode);
      }
      final int loopCount = _executePlayLoopClips(model);
      final vm.Aabb3? bounds = model.combinedWorldBounds;
      _modelBounds = bounds;
      if (bounds != null) {
        _executeMountFramedOrbit(_resolveAzimuth(model, bounds), bounds);
      }
      final int overlapCount = _scene.findCoplanarOverlaps().length;
      final bool hasDoorClips =
          model.findAnimationByName('Door_S_01_Open') != null &&
          model.findAnimationByName('Door_N_01_Open') != null;
      debugPrint(
        '已加载 ${asset.path}  循环=$loopCount  门=$hasDoorClips  共面重叠=$overlapCount',
      );
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _errorMessage = null;
        _isReady = true;
        _loopClipCount = loopCount;
        _hasDoorClips = hasDoorClips;
        _overlapCount = overlapCount;
      });
    } catch (error, stackTrace) {
      debugPrint('加载场景失败: $error\n$stackTrace');
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _errorMessage = error.toString();
        _isReady = false;
      });
    }
  }

  int _executePlayLoopClips(Node model) {
    final Node anchor = model.getChildByName('Alley_Root') ?? model;
    int played = 0;
    for (final String clipName in _loopClipNames) {
      final Animation? animation = model.findAnimationByName(clipName);
      if (animation == null || animation.channels.isEmpty) {
        debugPrint('未找到循环片段: $clipName');
        continue;
      }
      // 霓虹指针绑在第一个使用该材质的网格上（门楼、铺面）。
      // 这些网格留在 Alley_Root 上，片段直接挂在锚点，避免把整栋铺面挪走。
      final bool reparent = clipName != 'Neon_Pulse_Loop';
      if (_executeBindLoopClip(anchor, animation, reparent: reparent)) {
        played += 1;
      }
    }
    return played;
  }

  bool _executeBindLoopClip(
    Node anchor,
    Animation animation, {
    required bool reparent,
  }) {
    final Node host = reparent ? Node(name: '${animation.name}_Host') : anchor;
    if (reparent) {
      anchor.add(host);
      final Set<String> movedNames = <String>{};
      for (final channel in animation.channels) {
        final String nodeName = channel.bindTarget.nodeName;
        if (nodeName.isEmpty || !movedNames.add(nodeName)) {
          continue;
        }
        final Node? node = anchor.getChildByName(nodeName);
        if (node == null || node.parent != anchor) {
          continue;
        }
        node.detach();
        host.add(node);
      }
      if (host.children.isEmpty) {
        host.detach();
        debugPrint('循环片段 ${animation.name} 没有可绑定节点');
        return false;
      }
    }
    try {
      host.createAnimationClip(animation)
        ..loop = true
        ..play();
      return true;
    } catch (error) {
      debugPrint('播放 ${animation.name} 失败: $error');
      return false;
    }
  }

  void _executeToggleDoor(String doorName) {
    final Node? model = _model;
    if (model == null) {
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
      final AnimationClip clip = door.createAnimationClip(animation)..play();
      _doorClips[doorName] = clip;
    } catch (error) {
      debugPrint('播放 $clipName 失败: $error');
      return;
    }
    setState(() {
      if (isOpen) {
        _openDoors.remove(doorName);
      } else {
        _openDoors.add(doorName);
      }
    });
  }

  double _resolveAzimuth(Node model, vm.Aabb3 bounds) {
    final Node? spawn = model.getChildByName('Spawn_Camera_Start');
    if (spawn == null) {
      // 无 Spawn_Camera_Start 时 azimuth 仍为 0。导入根把 glTF 的 Z 取反，
      // azimuth 0 沿引擎 +Z 看，−Z 包因此顺着巷子前进方向；旧 +X 包长轴在 X，
      // 同一角度保持原来的侧向取景。
      return 0;
    }
    final double spawnZ = spawn.globalTransform.getTranslation().z;
    // azimuth 0 把相机放在目标 −Z 侧。入口在包围盒的哪一侧，机位就放在哪一侧。
    if (spawnZ >= bounds.center.z) {
      return math.pi;
    }
    return 0;
  }

  void _executeMountFramedOrbit(double azimuth, vm.Aabb3 bounds) {
    final OrbitCameraController previous = _orbitController;
    final double radius = math.max(
      (bounds.max - bounds.min).length * 0.5,
      1e-4,
    );
    _orbitController = _createOrbitController(
      azimuth: azimuth,
      target: bounds.center.clone(),
      distance: radius * 2 * 1.35,
    );
    if (previous.isAttached) {
      _cameraNode.removeComponent(previous);
    }
    _cameraNode.addComponent(_orbitController);
    _executeFrameModel(bounds);
  }

  void _executeFrameModel(vm.Aabb3 bounds) {
    final double radius = bounds.center.distanceTo(bounds.max);
    _orbitController.minDistance = math.max(0.2, radius * 0.02);
    _orbitController.maxDistance = math.max(40, radius * 12);
    _cameraComponent.projection = PerspectiveProjection(
      far: math.max(500, radius * 40),
    );
    _orbitController.frame(bounds, margin: 1.35);
  }

  void _executeResetView() {
    final vm.Aabb3? bounds = _modelBounds;
    final Node? model = _model;
    if (bounds == null || model == null) {
      return;
    }
    _executeMountFramedOrbit(_resolveAzimuth(model, bounds), bounds);
    setState(() {
      _selectedNodeName = null;
    });
  }

  void _executeInspectTap(Offset localPosition, Size viewSize) {
    if (!_isReady || viewSize.isEmpty) {
      return;
    }
    final Camera camera = _cameraComponent.toCamera();
    final vm.Ray ray = camera.screenPointToRay(localPosition, viewSize);
    final SceneRaycastHit? hit = _scene.raycast(ray);
    final String? selectedName;
    if (hit == null) {
      selectedName = null;
    } else if (hit.node.name.isEmpty) {
      selectedName = '(未命名节点)';
    } else {
      selectedName = hit.node.name;
    }
    setState(() {
      _selectedNodeName = selectedName;
    });
    if (hit != null) {
      debugPrint(
        '点选节点: ${hit.node.name}  命中点=${hit.worldPoint}  距离=${hit.distance.toStringAsFixed(2)}',
      );
    }
  }

  String _doorLabel(String doorName, bool isOpen) {
    final String side = doorName == 'Door_S_01' ? '南门' : '北门';
    return '$side${isOpen ? '关' : '开'}';
  }

  Widget _buildLoadingOverlay(BuildContext context, double progress) {
    return ColoredBox(
      color: const Color(0xFF0B1210),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '绛霓巷',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '正在加载 ${_activeAsset.label}… ${(progress * 100).clamp(0, 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: progress <= 0 ? null : progress,
                minHeight: 4,
                borderRadius: BorderRadius.circular(999),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssetButton() {
    return PopupMenuButton<_PackAsset>(
      tooltip: '切换资产',
      onSelected: (_PackAsset asset) {
        if (asset.path == _activeAsset.path) {
          return;
        }
        _executeLoadScene(asset);
      },
      itemBuilder: (BuildContext context) {
        return <PopupMenuEntry<_PackAsset>>[
          for (final _PackAsset asset in _packAssets)
            PopupMenuItem<_PackAsset>(
              value: asset,
              child: Text(
                asset.path == _activeAsset.path
                    ? '${asset.label}  ·  当前'
                    : asset.label,
              ),
            ),
        ];
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text('${_activeAsset.label} ▾'),
        ),
      ),
    );
  }

  Widget _buildHud() {
    final String axis = _activeAsset.looksAlongNegativeZ ? '前进 −Z' : '前进 +X';
    final String loopText = _loopClipCount > 0 ? '  ·  循环 $_loopClipCount' : '';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '单指拖：旋转  ·  双指捏：缩放  ·  双指拖：平移  ·  点击：选节点',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
            const Spacer(),
            if (_selectedNodeName != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '选中: $_selectedNodeName',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _overlapCount > 0
                    ? '$axis$loopText  ·  共面重叠 $_overlapCount 处'
                    : '$axis$loopText  ·  共面重叠 0',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _buildAssetButton(),
                if (_hasDoorClips)
                  ..._doorNames.map(
                    (String doorName) => FilledButton.tonal(
                      onPressed: _isReady
                          ? () => _executeToggleDoor(doorName)
                          : null,
                      child: Text(
                        _doorLabel(doorName, _openDoors.contains(doorName)),
                      ),
                    ),
                  ),
                FilledButton.tonal(
                  onPressed: _isReady ? _executeResetView : null,
                  child: const Text('重置视角'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0B1210),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.orangeAccent,
                  size: 40,
                ),
                const SizedBox(height: 12),
                const Text(
                  '场景加载失败',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => _executeLoadScene(_activeAsset),
                  child: const Text('重试'),
                ),
                const SizedBox(height: 12),
                _buildAssetButton(),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraControls(
            controller: _orbitController,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTapUp: (TapUpDetails details) {
                    _executeInspectTap(
                      details.localPosition,
                      Size(constraints.maxWidth, constraints.maxHeight),
                    );
                  },
                  child: SceneView(
                    _scene,
                    loading: _loading,
                    warmUp: true,
                    loadingBuilder: _buildLoadingOverlay,
                  ),
                );
              },
            ),
          ),
          if (_isReady) _buildHud(),
        ],
      ),
    );
  }
}
