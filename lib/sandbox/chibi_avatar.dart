import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

/// 概念图里的那个男孩：大头、黑发、粗黑框、红帽衫，手插在口袋里。
/// 没有绑定好的角色 glb，所以用图元搭。胸口只留一块白徽章，不照着不清的字描。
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

final vm.Vector4 _skin = vm.Vector4(1, 0.78, 0.66, 1);
final vm.Vector4 _hair = vm.Vector4(0.09, 0.07, 0.06, 1);
final vm.Vector4 _hoodie = vm.Vector4(0.86, 0.16, 0.13, 1);
final vm.Vector4 _hoodieDark = vm.Vector4(0.58, 0.09, 0.08, 1);
final vm.Vector4 _frame = vm.Vector4(0.07, 0.07, 0.08, 1);
final vm.Vector4 _eye = vm.Vector4(0.96, 0.96, 0.98, 1);
final vm.Vector4 _pupil = vm.Vector4(0.18, 0.13, 0.1, 1);
final vm.Vector4 _blush = vm.Vector4(0.96, 0.48, 0.46, 0.8);
final vm.Vector4 _badge = vm.Vector4(0.96, 0.94, 0.9, 1);
final vm.Vector4 _shoe = vm.Vector4(0.12, 0.1, 0.1, 1);
final vm.Vector4 _sole = vm.Vector4(0.93, 0.92, 0.88, 1);
final vm.Vector4 _string = vm.Vector4(0.95, 0.93, 0.88, 1);
final vm.Vector4 _shadow = vm.Vector4(0, 0, 0, 0.38);

ChibiRig buildChibiRig() {
  final Node root = Node(name: 'Chibi_Player');
  final Node pose = Node(name: 'Chibi_Pose');
  root.add(pose);
  _addTorso(pose);
  final Node head = Node(name: 'Chibi_Head');
  head.position = vm.Vector3(0, 1.08, 0);
  pose.add(head);
  _addHead(head);
  final Node armLeft = _addArm(pose, 'L', -1);
  final Node armRight = _addArm(pose, 'R', 1);
  armLeft.rotation = _pocketPose(0.5);
  armRight.rotation = _pocketPose(-0.5);
  final Node legLeft = _addLeg(pose, 'L', -1);
  final Node legRight = _addLeg(pose, 'R', 1);
  final Node shadow = _part(
    'Chibi_Shadow',
    SphereGeometry(radius: 0.34, segments: 14, rings: 8),
    _shadow,
    scale: vm.Vector3(1.15, 0.05, 1.15),
    position: vm.Vector3(0, 0.03, 0),
    blend: true,
  );
  root.add(shadow);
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

void _addTorso(Node pose) {
  pose.add(
    _part(
      'Chibi_Body',
      CuboidGeometry(vm.Vector3(0.5, 0.52, 0.34)),
      _hoodie,
      position: vm.Vector3(0, 0.7, 0),
    ),
  );
  pose.add(
    _part(
      'Chibi_Pocket',
      CuboidGeometry(vm.Vector3(0.3, 0.14, 0.08)),
      _hoodieDark,
      position: vm.Vector3(0, 0.58, 0.16),
    ),
  );
  pose.add(
    _part(
      'Chibi_Badge',
      SphereGeometry(radius: 0.045, segments: 12, rings: 8),
      _badge,
      position: vm.Vector3(0.08, 0.8, 0.17),
      scale: vm.Vector3(1, 1, 0.45),
    ),
  );
  pose.add(
    _part(
      'Chibi_Hood',
      SphereGeometry(radius: 0.22, segments: 16, rings: 10),
      _hoodieDark,
      position: vm.Vector3(0, 0.98, -0.08),
    ),
  );
  pose.add(
    _part(
      'Chibi_String_L',
      CylinderGeometry(
        bottomRadius: 0.012,
        topRadius: 0.008,
        height: 0.16,
        radialSegments: 6,
      ),
      _string,
      position: vm.Vector3(-0.04, 0.86, 0.16),
    ),
  );
  pose.add(
    _part(
      'Chibi_String_R',
      CylinderGeometry(
        bottomRadius: 0.012,
        topRadius: 0.008,
        height: 0.16,
        radialSegments: 6,
      ),
      _string,
      position: vm.Vector3(0.04, 0.86, 0.16),
    ),
  );
}

void _addHead(Node head) {
  head.add(
    _part(
      'Chibi_Skull',
      SphereGeometry(radius: 0.27, segments: 22, rings: 14),
      _skin,
    ),
  );
  head.add(
    _part(
      'Chibi_Hair',
      SphereGeometry(radius: 0.28, segments: 18, rings: 12),
      _hair,
      position: vm.Vector3(0, 0.06, -0.07),
    ),
  );
  head.add(
    _part(
      'Chibi_Bangs',
      SphereGeometry(radius: 0.16, segments: 14, rings: 8),
      _hair,
      position: vm.Vector3(0, 0.12, 0.12),
      scale: vm.Vector3(1.35, 0.42, 0.7),
    ),
  );
  _addHairSpikes(head);
  _addEye(head, -1);
  _addEye(head, 1);
  _addGlasses(head);
  head.add(
    _part(
      'Chibi_Blush_L',
      SphereGeometry(radius: 0.035, segments: 8, rings: 6),
      _blush,
      position: vm.Vector3(-0.12, -0.04, 0.22),
      scale: vm.Vector3(1.2, 0.7, 0.4),
      blend: true,
    ),
  );
  head.add(
    _part(
      'Chibi_Blush_R',
      SphereGeometry(radius: 0.035, segments: 8, rings: 6),
      _blush,
      position: vm.Vector3(0.12, -0.04, 0.22),
      scale: vm.Vector3(1.2, 0.7, 0.4),
      blend: true,
    ),
  );
  head.add(
    _part(
      'Chibi_Mouth',
      CuboidGeometry(vm.Vector3(0.07, 0.015, 0.02)),
      _pupil,
      position: vm.Vector3(0, -0.1, 0.25),
    ),
  );
}

void _addHairSpikes(Node head) {
  final List<vm.Vector3> spots = <vm.Vector3>[
    vm.Vector3(0, 0.24, 0.02),
    vm.Vector3(-0.12, 0.2, 0.02),
    vm.Vector3(0.13, 0.19, 0),
    vm.Vector3(-0.05, 0.22, -0.08),
    vm.Vector3(0.06, 0.21, -0.09),
  ];
  for (int index = 0; index < spots.length; index++) {
    final Node spike = _part(
      'Chibi_Spike_$index',
      CylinderGeometry(
        bottomRadius: 0.055,
        topRadius: 0,
        height: 0.18,
        radialSegments: 7,
      ),
      _hair,
      position: spots[index],
    );
    spike.rotation = vm.Quaternion.axisAngle(
      vm.Vector3(1, 0, 0.2).normalized(),
      -0.15 + index * 0.12,
    );
    head.add(spike);
  }
}

void _addEye(Node head, double side) {
  final double x = 0.085 * side;
  head.add(
    _part(
      'Chibi_Eye_${side < 0 ? 'L' : 'R'}',
      SphereGeometry(radius: 0.055, segments: 12, rings: 8),
      _eye,
      position: vm.Vector3(x, 0.02, 0.22),
      scale: vm.Vector3(1, 1.15, 0.55),
    ),
  );
  head.add(
    _part(
      'Chibi_Pupil_${side < 0 ? 'L' : 'R'}',
      SphereGeometry(radius: 0.028, segments: 10, rings: 6),
      _pupil,
      position: vm.Vector3(x, 0.015, 0.25),
    ),
  );
  head.add(
    _part(
      'Chibi_Catch_${side < 0 ? 'L' : 'R'}',
      SphereGeometry(radius: 0.01, segments: 6, rings: 4),
      _eye,
      position: vm.Vector3(x + 0.012, 0.03, 0.268),
    ),
  );
}

void _addGlasses(Node head) {
  for (final double side in <double>[-1, 1]) {
    final double x = 0.09 * side;
    head.add(
      _part(
        'Chibi_Rim_T_$side',
        CuboidGeometry(vm.Vector3(0.15, 0.022, 0.02)),
        _frame,
        position: vm.Vector3(x, 0.085, 0.25),
      ),
    );
    head.add(
      _part(
        'Chibi_Rim_B_$side',
        CuboidGeometry(vm.Vector3(0.15, 0.022, 0.02)),
        _frame,
        position: vm.Vector3(x, -0.04, 0.25),
      ),
    );
    head.add(
      _part(
        'Chibi_Rim_O_$side',
        CuboidGeometry(vm.Vector3(0.022, 0.12, 0.02)),
        _frame,
        position: vm.Vector3(x + 0.07 * side, 0.022, 0.25),
      ),
    );
    head.add(
      _part(
        'Chibi_Rim_I_$side',
        CuboidGeometry(vm.Vector3(0.02, 0.1, 0.02)),
        _frame,
        position: vm.Vector3(x - 0.06 * side, 0.022, 0.25),
      ),
    );
    head.add(
      _part(
        'Chibi_Temple_$side',
        CuboidGeometry(vm.Vector3(0.018, 0.018, 0.16)),
        _frame,
        position: vm.Vector3(x + 0.08 * side, 0.07, 0.16),
      ),
    );
  }
  head.add(
    _part(
      'Chibi_Bridge',
      CuboidGeometry(vm.Vector3(0.06, 0.018, 0.02)),
      _frame,
      position: vm.Vector3(0, 0.03, 0.25),
    ),
  );
}

Node _addArm(Node pose, String sideName, double side) {
  final Node arm = Node(name: 'Chibi_Arm_$sideName');
  arm.position = vm.Vector3(0.3 * side, 0.92, 0.02);
  arm.add(
    _part(
      'Chibi_Sleeve_$sideName',
      CylinderGeometry(
        bottomRadius: 0.07,
        topRadius: 0.06,
        height: 0.32,
        radialSegments: 12,
      ),
      _hoodie,
      position: vm.Vector3(0, -0.16, 0),
    ),
  );
  arm.add(
    _part(
      'Chibi_Hand_$sideName',
      SphereGeometry(radius: 0.055, segments: 10, rings: 8),
      _skin,
      position: vm.Vector3(0, -0.34, 0.02),
    ),
  );
  pose.add(arm);
  return arm;
}

Node _addLeg(Node pose, String sideName, double side) {
  final Node leg = Node(name: 'Chibi_Leg_$sideName');
  leg.position = vm.Vector3(0.11 * side, 0.46, 0);
  leg.add(
    _part(
      'Chibi_Thigh_$sideName',
      CylinderGeometry(
        bottomRadius: 0.075,
        topRadius: 0.08,
        height: 0.3,
        radialSegments: 12,
      ),
      _hoodieDark,
      position: vm.Vector3(0, -0.15, 0),
    ),
  );
  leg.add(
    _part(
      'Chibi_Shoe_$sideName',
      SphereGeometry(radius: 0.07, segments: 10, rings: 8),
      _shoe,
      position: vm.Vector3(0, -0.32, 0.04),
      scale: vm.Vector3(1, 0.72, 1.45),
    ),
  );
  leg.add(
    _part(
      'Chibi_Sole_$sideName',
      CuboidGeometry(vm.Vector3(0.1, 0.02, 0.16)),
      _sole,
      position: vm.Vector3(0, -0.36, 0.04),
    ),
  );
  pose.add(leg);
  return leg;
}

vm.Quaternion _pocketPose(double roll) {
  final vm.Quaternion pitch = vm.Quaternion.axisAngle(
    vm.Vector3(1, 0, 0),
    -1.05,
  );
  final vm.Quaternion turn = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), roll);
  return turn * pitch;
}

Node _part(
  String name,
  MeshGeometry geometry,
  vm.Vector4 color, {
  vm.Vector3? position,
  vm.Vector3? scale,
  bool blend = false,
}) {
  final UnlitMaterial material = UnlitMaterial()
    ..baseColorFactor = color
    ..displayReferred = true
    ..vertexColorWeight = 0;
  if (blend) {
    material.alphaMode = AlphaMode.blend;
  }
  final Node node = Node(name: name, mesh: Mesh(geometry, material));
  if (position != null) {
    node.position = position;
  }
  if (scale != null) {
    node.scale = scale;
  }
  return node;
}
