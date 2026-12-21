import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

/// 概念图里的男孩。没有角色 glb，只能用圆润的形体去靠近那张图：
/// 大头、蓬松黑发、粗框眼镜、红帽衫、手插口袋。
/// 胸口只留白徽章，不描图上的字。
class ChibiRig {
  ChibiRig({
    required this.root,
    required this.pose,
    required this.head,
    required this.armLeft,
    required this.armRight,
    required this.legLeft,
    required this.legRight,
    required this.shadow,
  });

  final Node root;
  final Node pose;
  final Node head;
  final Node armLeft;
  final Node armRight;
  final Node legLeft;
  final Node legRight;
  final Node shadow;
}

final vm.Vector4 _skin = vm.Vector4(0.98, 0.78, 0.68, 1);
final vm.Vector4 _skinDeep = vm.Vector4(0.9, 0.62, 0.54, 1);
final vm.Vector4 _hair = vm.Vector4(0.07, 0.05, 0.045, 1);
final vm.Vector4 _hairSoft = vm.Vector4(0.14, 0.1, 0.08, 1);
final vm.Vector4 _hoodie = vm.Vector4(0.78, 0.16, 0.14, 1);
final vm.Vector4 _hoodieDark = vm.Vector4(0.55, 0.1, 0.1, 1);
final vm.Vector4 _frame = vm.Vector4(0.12, 0.08, 0.07, 1);
final vm.Vector4 _eye = vm.Vector4(0.97, 0.96, 0.94, 1);
final vm.Vector4 _iris = vm.Vector4(0.38, 0.24, 0.16, 1);
final vm.Vector4 _pupil = vm.Vector4(0.08, 0.06, 0.05, 1);
final vm.Vector4 _blush = vm.Vector4(0.92, 0.48, 0.44, 0.55);
final vm.Vector4 _badge = vm.Vector4(0.96, 0.94, 0.9, 1);
final vm.Vector4 _shoe = vm.Vector4(0.16, 0.12, 0.11, 1);
final vm.Vector4 _sole = vm.Vector4(0.9, 0.88, 0.84, 1);
final vm.Vector4 _string = vm.Vector4(0.72, 0.16, 0.14, 1);
final vm.Vector4 _tip = vm.Vector4(0.75, 0.75, 0.78, 1);
final vm.Vector4 _shadow = vm.Vector4(0, 0, 0, 0.32);
final vm.Vector4 _brow = vm.Vector4(0.16, 0.1, 0.08, 1);

ChibiRig buildChibiRig() {
  final Node root = Node(name: 'Chibi_Player');
  final Node pose = Node(name: 'Chibi_Pose');
  root.add(pose);
  _addTorso(pose);
  final Node head = Node(name: 'Chibi_Head');
  head.position = vm.Vector3(0, 1.02, 0.02);
  pose.add(head);
  _addHead(head);
  final Node armLeft = _addArm(pose, 'L', -1);
  final Node armRight = _addArm(pose, 'R', 1);
  armLeft.rotation = _pocketPose(0.42);
  armRight.rotation = _pocketPose(-0.42);
  final Node legLeft = _addLeg(pose, 'L', -1);
  final Node legRight = _addLeg(pose, 'R', 1);
  final Node shadow = _part(
    'Chibi_Shadow',
    SphereGeometry(radius: 0.36, segments: 16, rings: 8),
    _shadow,
    roughness: 1,
    scale: vm.Vector3(1.2, 0.04, 1.2),
    position: vm.Vector3(0, 0.02, 0),
    blend: true,
    lit: false,
  );
  root.add(shadow);
  _addKeyLight(root);
  return ChibiRig(
    root: root,
    pose: pose,
    head: head,
    armLeft: armLeft,
    armRight: armRight,
    legLeft: legLeft,
    legRight: legRight,
    shadow: shadow,
  );
}

void _addKeyLight(Node root) {
  final Node lamp = Node(name: 'Chibi_Key');
  lamp.position = vm.Vector3(0.45, 1.55, 1.05);
  lamp.addComponent(
    PointLightComponent(
      PointLight(
        color: vm.Vector3(1, 0.93, 0.86),
        intensity: 3.2,
        range: 3.4,
        falloffExponent: 1.5,
        radius: 0.2,
      ),
    ),
  );
  root.add(lamp);
}

void _addTorso(Node pose) {
  pose.add(
    _part(
      'Chibi_Neck',
      CylinderGeometry(
        bottomRadius: 0.09,
        topRadius: 0.08,
        height: 0.1,
        radialSegments: 14,
      ),
      _skin,
      roughness: 0.48,
      position: vm.Vector3(0, 0.78, 0.01),
    ),
  );
  pose.add(
    _part(
      'Chibi_Body',
      SphereGeometry(radius: 0.28, segments: 22, rings: 14),
      _hoodie,
      roughness: 0.72,
      position: vm.Vector3(0, 0.58, 0),
      scale: vm.Vector3(1.05, 0.92, 0.78),
    ),
  );
  pose.add(
    _part(
      'Chibi_Hem',
      SphereGeometry(radius: 0.24, segments: 18, rings: 12),
      _hoodie,
      roughness: 0.74,
      position: vm.Vector3(0, 0.4, 0.01),
      scale: vm.Vector3(1.12, 0.55, 0.82),
    ),
  );
  pose.add(
    _part(
      'Chibi_Hood',
      SphereGeometry(radius: 0.2, segments: 18, rings: 12),
      _hoodieDark,
      roughness: 0.7,
      position: vm.Vector3(0, 0.74, -0.1),
      scale: vm.Vector3(1.25, 0.7, 0.85),
    ),
  );
  pose.add(
    _part(
      'Chibi_Collar_L',
      SphereGeometry(radius: 0.08, segments: 12, rings: 8),
      _hoodie,
      roughness: 0.7,
      position: vm.Vector3(-0.1, 0.74, 0.08),
      scale: vm.Vector3(1.1, 0.7, 0.8),
    ),
  );
  pose.add(
    _part(
      'Chibi_Collar_R',
      SphereGeometry(radius: 0.08, segments: 12, rings: 8),
      _hoodie,
      roughness: 0.7,
      position: vm.Vector3(0.1, 0.74, 0.08),
      scale: vm.Vector3(1.1, 0.7, 0.8),
    ),
  );
  pose.add(
    _part(
      'Chibi_Pocket',
      SphereGeometry(radius: 0.16, segments: 16, rings: 10),
      _hoodieDark,
      roughness: 0.76,
      position: vm.Vector3(0, 0.46, 0.16),
      scale: vm.Vector3(1.15, 0.55, 0.42),
    ),
  );
  pose.add(
    _part(
      'Chibi_HandIn_L',
      SphereGeometry(radius: 0.045, segments: 10, rings: 8),
      _hoodieDark,
      roughness: 0.7,
      position: vm.Vector3(-0.08, 0.48, 0.2),
      scale: vm.Vector3(1.1, 0.7, 0.6),
    ),
  );
  pose.add(
    _part(
      'Chibi_HandIn_R',
      SphereGeometry(radius: 0.045, segments: 10, rings: 8),
      _hoodieDark,
      roughness: 0.7,
      position: vm.Vector3(0.08, 0.48, 0.2),
      scale: vm.Vector3(1.1, 0.7, 0.6),
    ),
  );
  pose.add(
    _part(
      'Chibi_Badge',
      SphereGeometry(radius: 0.038, segments: 12, rings: 8),
      _badge,
      roughness: 0.4,
      position: vm.Vector3(0.1, 0.64, 0.2),
      scale: vm.Vector3(1, 1, 0.35),
    ),
  );
  _addString(pose, 'L', -1);
  _addString(pose, 'R', 1);
}

void _addString(Node pose, String sideName, double side) {
  pose.add(
    _part(
      'Chibi_String_$sideName',
      CylinderGeometry(
        bottomRadius: 0.01,
        topRadius: 0.01,
        height: 0.2,
        radialSegments: 8,
      ),
      _string,
      roughness: 0.55,
      position: vm.Vector3(0.035 * side, 0.64, 0.2),
    ),
  );
  pose.add(
    _part(
      'Chibi_Tip_$sideName',
      CylinderGeometry(
        bottomRadius: 0.014,
        topRadius: 0.014,
        height: 0.03,
        radialSegments: 8,
      ),
      _tip,
      roughness: 0.3,
      position: vm.Vector3(0.035 * side, 0.53, 0.2),
    ),
  );
}

void _addHead(Node head) {
  head.add(
    _part(
      'Chibi_Skull',
      SphereGeometry(radius: 0.33, segments: 28, rings: 18),
      _skin,
      roughness: 0.46,
      scale: vm.Vector3(1.02, 1.05, 0.96),
    ),
  );
  head.add(
    _part(
      'Chibi_Ear_L',
      SphereGeometry(radius: 0.07, segments: 12, rings: 8),
      _skinDeep,
      roughness: 0.5,
      position: vm.Vector3(-0.32, -0.02, 0),
      scale: vm.Vector3(0.45, 1, 0.7),
    ),
  );
  head.add(
    _part(
      'Chibi_Ear_R',
      SphereGeometry(radius: 0.07, segments: 12, rings: 8),
      _skinDeep,
      roughness: 0.5,
      position: vm.Vector3(0.32, -0.02, 0),
      scale: vm.Vector3(0.45, 1, 0.7),
    ),
  );
  _addHair(head);
  _addBrow(head, -1);
  _addBrow(head, 1);
  _addEye(head, -1);
  _addEye(head, 1);
  _addGlasses(head);
  head.add(
    _part(
      'Chibi_Nose',
      SphereGeometry(radius: 0.028, segments: 10, rings: 8),
      _skinDeep,
      roughness: 0.5,
      position: vm.Vector3(0, -0.02, 0.31),
      scale: vm.Vector3(0.8, 0.7, 0.7),
    ),
  );
  head.add(
    _part(
      'Chibi_Blush_L',
      SphereGeometry(radius: 0.045, segments: 10, rings: 6),
      _blush,
      roughness: 0.6,
      position: vm.Vector3(-0.16, -0.06, 0.26),
      scale: vm.Vector3(1.3, 0.7, 0.35),
      blend: true,
    ),
  );
  head.add(
    _part(
      'Chibi_Blush_R',
      SphereGeometry(radius: 0.045, segments: 10, rings: 6),
      _blush,
      roughness: 0.6,
      position: vm.Vector3(0.16, -0.06, 0.26),
      scale: vm.Vector3(1.3, 0.7, 0.35),
      blend: true,
    ),
  );
  _addSmile(head);
}

void _addHair(Node head) {
  final List<_HairClump> clumps = <_HairClump>[
    _HairClump(vm.Vector3(0, 0.22, -0.04), vm.Vector3(1.15, 0.72, 1.05), 0),
    _HairClump(
      vm.Vector3(-0.16, 0.16, -0.02),
      vm.Vector3(0.85, 0.7, 0.9),
      0.35,
    ),
    _HairClump(
      vm.Vector3(0.17, 0.15, -0.03),
      vm.Vector3(0.88, 0.68, 0.9),
      -0.3,
    ),
    _HairClump(
      vm.Vector3(-0.24, 0.04, -0.04),
      vm.Vector3(0.55, 0.85, 0.7),
      0.5,
    ),
    _HairClump(
      vm.Vector3(0.25, 0.03, -0.05),
      vm.Vector3(0.55, 0.82, 0.7),
      -0.45,
    ),
    _HairClump(vm.Vector3(0, 0.1, -0.2), vm.Vector3(1.05, 0.8, 0.7), 0),
    _HairClump(vm.Vector3(-0.1, 0.26, 0.02), vm.Vector3(0.42, 0.55, 0.4), 0.4),
    _HairClump(vm.Vector3(0.08, 0.28, 0), vm.Vector3(0.38, 0.62, 0.36), -0.25),
    _HairClump(vm.Vector3(0.02, 0.18, 0.16), vm.Vector3(0.7, 0.38, 0.45), 0.1),
    _HairClump(
      vm.Vector3(-0.14, 0.14, 0.16),
      vm.Vector3(0.55, 0.32, 0.4),
      0.45,
    ),
    _HairClump(vm.Vector3(0.15, 0.13, 0.15), vm.Vector3(0.52, 0.3, 0.4), -0.4),
    _HairClump(vm.Vector3(0.2, 0.22, 0.04), vm.Vector3(0.36, 0.5, 0.32), -0.7),
  ];
  for (int index = 0; index < clumps.length; index++) {
    final _HairClump clump = clumps[index];
    final Node node = _part(
      'Chibi_Hair_$index',
      SphereGeometry(radius: 0.16, segments: 14, rings: 10),
      index.isEven ? _hair : _hairSoft,
      roughness: 0.38,
      position: clump.position,
      scale: clump.scale,
    );
    node.rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), clump.roll);
    head.add(node);
  }
}

void _addBrow(Node head, double side) {
  final Node brow = _part(
    'Chibi_Brow_${side < 0 ? 'L' : 'R'}',
    SphereGeometry(radius: 0.05, segments: 10, rings: 6),
    _brow,
    roughness: 0.5,
    position: vm.Vector3(0.1 * side, 0.12, 0.28),
    scale: vm.Vector3(1.5, 0.28, 0.35),
  );
  brow.rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), -0.12 * side);
  head.add(brow);
}

void _addEye(Node head, double side) {
  final String tag = side < 0 ? 'L' : 'R';
  final double x = 0.105 * side;
  head.add(
    _part(
      'Chibi_Eye_$tag',
      SphereGeometry(radius: 0.078, segments: 16, rings: 12),
      _eye,
      roughness: 0.18,
      position: vm.Vector3(x, 0.02, 0.27),
      scale: vm.Vector3(1, 1.12, 0.62),
    ),
  );
  head.add(
    _part(
      'Chibi_Iris_$tag',
      SphereGeometry(radius: 0.05, segments: 14, rings: 10),
      _iris,
      roughness: 0.22,
      position: vm.Vector3(x, 0.012, 0.31),
      scale: vm.Vector3(1, 1.05, 0.45),
    ),
  );
  head.add(
    _part(
      'Chibi_Pupil_$tag',
      SphereGeometry(radius: 0.026, segments: 12, rings: 8),
      _pupil,
      roughness: 0.2,
      position: vm.Vector3(x, 0.01, 0.328),
    ),
  );
  head.add(
    _part(
      'Chibi_CatchA_$tag',
      SphereGeometry(radius: 0.014, segments: 8, rings: 6),
      _eye,
      roughness: 0.1,
      position: vm.Vector3(x + 0.016, 0.032, 0.338),
    ),
  );
  head.add(
    _part(
      'Chibi_CatchB_$tag',
      SphereGeometry(radius: 0.008, segments: 6, rings: 4),
      _eye,
      roughness: 0.1,
      position: vm.Vector3(x - 0.012, 0.0, 0.336),
    ),
  );
}

void _addGlasses(Node head) {
  for (final double side in <double>[-1, 1]) {
    final double x = 0.11 * side;
    final String tag = side < 0 ? 'L' : 'R';
    head.add(
      _part(
        'Chibi_RimT_$tag',
        CylinderGeometry(
          bottomRadius: 0.014,
          topRadius: 0.014,
          height: 0.17,
          radialSegments: 8,
        ),
        _frame,
        roughness: 0.32,
        position: vm.Vector3(x, 0.1, 0.33),
      )..rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), 1.5708),
    );
    head.add(
      _part(
        'Chibi_RimB_$tag',
        CylinderGeometry(
          bottomRadius: 0.014,
          topRadius: 0.014,
          height: 0.17,
          radialSegments: 8,
        ),
        _frame,
        roughness: 0.32,
        position: vm.Vector3(x, -0.055, 0.33),
      )..rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), 1.5708),
    );
    head.add(
      _part(
        'Chibi_RimO_$tag',
        CylinderGeometry(
          bottomRadius: 0.014,
          topRadius: 0.014,
          height: 0.15,
          radialSegments: 8,
        ),
        _frame,
        roughness: 0.32,
        position: vm.Vector3(x + 0.085 * side, 0.022, 0.33),
      ),
    );
    head.add(
      _part(
        'Chibi_RimI_$tag',
        CylinderGeometry(
          bottomRadius: 0.013,
          topRadius: 0.013,
          height: 0.14,
          radialSegments: 8,
        ),
        _frame,
        roughness: 0.32,
        position: vm.Vector3(x - 0.078 * side, 0.022, 0.33),
      ),
    );
    for (final double cornerX in <double>[-0.08, 0.08]) {
      for (final double cornerY in <double>[-0.055, 0.1]) {
        head.add(
          _part(
            'Chibi_Corner_${tag}_${cornerX}_$cornerY',
            SphereGeometry(radius: 0.016, segments: 8, rings: 6),
            _frame,
            roughness: 0.32,
            position: vm.Vector3(x + cornerX, cornerY, 0.33),
          ),
        );
      }
    }
    head.add(
      _part(
        'Chibi_Temple_$tag',
        CylinderGeometry(
          bottomRadius: 0.01,
          topRadius: 0.01,
          height: 0.18,
          radialSegments: 8,
        ),
        _frame,
        roughness: 0.32,
        position: vm.Vector3(x + 0.09 * side, 0.08, 0.22),
      )..rotation = vm.Quaternion.axisAngle(vm.Vector3(1, 0, 0), 1.5708),
    );
  }
  head.add(
    _part(
      'Chibi_Bridge',
      CylinderGeometry(
        bottomRadius: 0.012,
        topRadius: 0.012,
        height: 0.05,
        radialSegments: 8,
      ),
      _frame,
      roughness: 0.32,
      position: vm.Vector3(0, 0.03, 0.335),
    )..rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), 1.5708),
  );
}

void _addSmile(Node head) {
  const List<double> xs = <double>[-0.028, -0.014, 0, 0.014, 0.028];
  const List<double> ys = <double>[-0.108, -0.116, -0.12, -0.116, -0.108];
  for (int index = 0; index < xs.length; index++) {
    head.add(
      _part(
        'Chibi_Smile_$index',
        SphereGeometry(radius: 0.008, segments: 6, rings: 4),
        _brow,
        roughness: 0.45,
        position: vm.Vector3(xs[index], ys[index], 0.315),
      ),
    );
  }
}

Node _addArm(Node pose, String sideName, double side) {
  final Node arm = Node(name: 'Chibi_Arm_$sideName');
  arm.position = vm.Vector3(0.27 * side, 0.68, 0.02);
  arm.add(
    _part(
      'Chibi_Sleeve_$sideName',
      CapsuleGeometry(radius: 0.075, height: 0.16, radialSegments: 12),
      _hoodie,
      roughness: 0.72,
      position: vm.Vector3(0, -0.14, 0),
    ),
  );
  arm.add(
    _part(
      'Chibi_Cuff_$sideName',
      CylinderGeometry(
        bottomRadius: 0.078,
        topRadius: 0.07,
        height: 0.05,
        radialSegments: 12,
      ),
      _hoodieDark,
      roughness: 0.7,
      position: vm.Vector3(0, -0.28, 0),
    ),
  );
  arm.add(
    _part(
      'Chibi_Hand_$sideName',
      SphereGeometry(radius: 0.048, segments: 10, rings: 8),
      _skin,
      roughness: 0.46,
      position: vm.Vector3(0, -0.33, 0.01),
      scale: vm.Vector3(0.9, 1.05, 0.75),
    ),
  );
  pose.add(arm);
  return arm;
}

Node _addLeg(Node pose, String sideName, double side) {
  final Node leg = Node(name: 'Chibi_Leg_$sideName');
  leg.position = vm.Vector3(0.09 * side, 0.34, 0);
  leg.add(
    _part(
      'Chibi_Thigh_$sideName',
      CapsuleGeometry(radius: 0.07, height: 0.1, radialSegments: 12),
      _hoodieDark,
      roughness: 0.74,
      position: vm.Vector3(0, -0.1, 0),
    ),
  );
  leg.add(
    _part(
      'Chibi_Shoe_$sideName',
      SphereGeometry(radius: 0.065, segments: 12, rings: 8),
      _shoe,
      roughness: 0.4,
      position: vm.Vector3(0, -0.22, 0.03),
      scale: vm.Vector3(1, 0.7, 1.45),
    ),
  );
  leg.add(
    _part(
      'Chibi_Sole_$sideName',
      SphereGeometry(radius: 0.06, segments: 10, rings: 6),
      _sole,
      roughness: 0.55,
      position: vm.Vector3(0, -0.25, 0.03),
      scale: vm.Vector3(1.05, 0.22, 1.5),
    ),
  );
  pose.add(leg);
  return leg;
}

vm.Quaternion _pocketPose(double roll) {
  final vm.Quaternion pitch = vm.Quaternion.axisAngle(
    vm.Vector3(1, 0, 0),
    -0.95,
  );
  final vm.Quaternion turn = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), roll);
  return turn * pitch;
}

class _HairClump {
  _HairClump(this.position, this.scale, this.roll);

  final vm.Vector3 position;
  final vm.Vector3 scale;
  final double roll;
}

Node _part(
  String name,
  MeshGeometry geometry,
  vm.Vector4 color, {
  required double roughness,
  vm.Vector3? position,
  vm.Vector3? scale,
  bool blend = false,
  bool lit = true,
}) {
  final Node node = Node(name: name);
  if (lit) {
    final PhysicallyBasedMaterial material = PhysicallyBasedMaterial()
      ..baseColorFactor = color
      ..metallicFactor = 0
      ..roughnessFactor = roughness
      ..vertexColorWeight = 0
      ..emissiveFactor = vm.Vector4(
        color.x * 0.18,
        color.y * 0.18,
        color.z * 0.18,
        1,
      )
      ..emissiveStrength = 1;
    if (blend) {
      material.alphaMode = AlphaMode.blend;
    }
    node.addComponent(MeshComponent(Mesh(geometry, material)));
  } else {
    final UnlitMaterial material = UnlitMaterial()
      ..baseColorFactor = color
      ..displayReferred = true
      ..vertexColorWeight = 0;
    if (blend) {
      material.alphaMode = AlphaMode.blend;
    }
    node.addComponent(MeshComponent(Mesh(geometry, material)));
  }
  if (position != null) {
    node.position = position;
  }
  if (scale != null) {
    node.scale = scale;
  }
  return node;
}
