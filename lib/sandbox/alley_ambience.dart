import 'package:flutter/foundation.dart';
import 'package:flutter_scene/scene.dart';

/// 手机上默认走进的那一档。Hero 太大，不拿来当沙箱。
const String alleyRuntimeAssetPath = 'assets/alley_runtime.glb';

/// 灯笼和棚布挂到各自的宿主上，避免同一个 AnimationPlayer
/// 把互不重叠的片段权重收成 1/N。霓虹留在 Alley_Root：
/// 材质指针绑在门楼和铺面网格上，挪走会把整栋铺面带走。
const List<String> alleyLoopClipNames = <String>[
  'Lantern_Sway_Loop',
  'Cloth_Awning_Loop',
  'Neon_Pulse_Loop',
];

int executePlayAlleyLoops(Node model) {
  final Node anchor = model.getChildByName('Alley_Root') ?? model;
  int played = 0;
  for (final String clipName in alleyLoopClipNames) {
    final Animation? animation = model.findAnimationByName(clipName);
    if (animation == null || animation.channels.isEmpty) {
      debugPrint('未找到循环片段: $clipName');
      continue;
    }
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
