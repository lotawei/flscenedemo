import 'dart:math' as math;

import 'package:flutter/material.dart';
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
      title: 'Flutter Scene Demo',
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

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  static const String _modelAssetPath = 'assets/JiangniAlley_Showcase.glb';
  final Scene _scene = Scene();
  final ResourceGroup _loading = ResourceGroup();
  final Node _cameraNode = Node(name: 'inspect_camera');
  late final OrbitCameraController _orbitController;
  late final CameraComponent _cameraComponent;
  String? _errorMessage;
  vm.Aabb3? _modelBounds;
  bool _isReady = false;
  int _overlapCount = 0;
  String? _selectedNodeName;

  @override
  void initState() {
    super.initState();
    _cameraComponent = CameraComponent(
      projection: PerspectiveProjection(far: 5000),
      activateOnMount: true,
    );
    _orbitController = OrbitCameraController(
      target: vm.Vector3.zero(),
      distance: 12,
      polar: 0.35,
      minDistance: 0.3,
      maxDistance: 400,
      rotateSpeed: math.pi,
      dollySpeed: 0.2,
      panSpeed: 1.2,
      smoothing: 0.1,
    );
    _cameraNode
      ..addComponent(_cameraComponent)
      ..addComponent(_orbitController);
    _executeLoadScene();
  }

  Future<void> _executeLoadScene() async {
    try {
      await Scene.initializeStaticResources();
      final Future<Node> modelFuture = _loading.add(
        Node.fromGlbAsset(_modelAssetPath),
      );
      final Node model = await modelFuture;
      _scene.add(model);
      if (_cameraNode.parent == null) {
        _scene.add(_cameraNode);
      }
      final vm.Aabb3? bounds = model.combinedWorldBounds;
      _modelBounds = bounds;
      if (bounds != null) {
        _executeFrameModel(bounds);
      }
      _overlapCount = _scene.findCoplanarOverlaps().length;
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = null;
        _isReady = true;
      });
    } catch (error, stackTrace) {
      debugPrint('加载场景失败: $error\n$stackTrace');
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.toString();
        _isReady = false;
      });
    }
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
    if (bounds == null) {
      return;
    }
    _executeFrameModel(bounds);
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
    setState(() {
      _selectedNodeName = hit?.node.name.isNotEmpty == true
          ? hit!.node.name
          : (hit == null ? null : '(未命名节点)');
    });
    if (hit != null) {
      debugPrint(
        '点选节点: ${hit.node.name}  命中点=${hit.worldPoint}  距离=${hit.distance.toStringAsFixed(2)}',
      );
    }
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
                '江南巷弄',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '正在加载 3D 场景… ${(progress * 100).clamp(0, 100).toStringAsFixed(0)}%',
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

  Widget _buildHud() {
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '选中: $_selectedNodeName',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _overlapCount > 0
                        ? '共面重叠 $_overlapCount 处（易闪烁，可近看验证）'
                        : 'JiangniAlley · 手势巡检',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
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
                const Icon(Icons.error_outline, color: Colors.orangeAccent, size: 40),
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
                  onPressed: () {
                    setState(() {
                      _errorMessage = null;
                    });
                    _executeLoadScene();
                  },
                  child: const Text('重试'),
                ),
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
          _buildHud(),
        ],
      ),
    );
  }
}
