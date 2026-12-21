import 'dart:math' as math;

import 'package:vector_math/vector_math.dart' as vm;

/// 角色脚能落的那一段巷道。X 是路宽，Z 是巷子纵深。
class StreetLimits {
  const StreetLimits({
    required this.minX,
    required this.maxX,
    required this.minZ,
    required this.maxZ,
    required this.groundY,
  });

  final double minX;
  final double maxX;
  final double minZ;
  final double maxZ;
  final double groundY;

  vm.Vector3 clamp(vm.Vector3 position) {
    return vm.Vector3(
      clampDouble(position.x, minX, maxX),
      position.y,
      clampDouble(position.z, minZ, maxZ),
    );
  }
}

class StreetSpot {
  const StreetSpot({
    required this.id,
    required this.position,
    required this.label,
    required this.isDoor,
  });

  final String id;
  final vm.Vector3 position;
  final String label;
  final bool isDoor;
}

class StreetReading {
  const StreetReading({required this.place, this.doorId});

  final String place;
  final String? doorId;
}

double clampDouble(double value, double min, double max) {
  if (min > max) {
    return (min + max) * 0.5;
  }
  if (value < min) {
    return min;
  }
  if (value > max) {
    return max;
  }
  return value;
}

double distanceXZ(vm.Vector3 a, vm.Vector3 b) {
  final double dx = a.x - b.x;
  final double dz = a.z - b.z;
  return math.sqrt(dx * dx + dz * dz);
}

/// [block] 来自 Bounds_Scene。太小或太大就退回路中心一条直巷。
StreetLimits deriveStreetLimits({
  required vm.Aabb3? block,
  required vm.Vector3 spawn,
  double roadHalfWidth = 2.8,
  double endInset = 0.85,
}) {
  if (block == null || !_isUsableBlock(block)) {
    return StreetLimits(
      minX: spawn.x - roadHalfWidth,
      maxX: spawn.x + roadHalfWidth,
      minZ: spawn.z - 2.2,
      maxZ: spawn.z + 18,
      groundY: spawn.y,
    );
  }
  double minX = math.max(block.min.x + 0.35, spawn.x - roadHalfWidth);
  double maxX = math.min(block.max.x - 0.35, spawn.x + roadHalfWidth);
  if (minX > spawn.x || maxX < spawn.x || minX > maxX) {
    minX = spawn.x - roadHalfWidth;
    maxX = spawn.x + roadHalfWidth;
  }
  double minZ = block.min.z + endInset;
  double maxZ = block.max.z - endInset;
  if (minZ > maxZ) {
    minZ = block.min.z;
    maxZ = block.max.z;
  }
  if (spawn.z < minZ) {
    minZ = spawn.z - 0.4;
  }
  if (spawn.z > maxZ) {
    maxZ = spawn.z + 0.4;
  }
  return StreetLimits(
    minX: minX,
    maxX: maxX,
    minZ: minZ,
    maxZ: maxZ,
    groundY: spawn.y,
  );
}

bool _isUsableBlock(vm.Aabb3 block) {
  final vm.Vector3 size = block.max - block.min;
  final double width = math.min(size.x, size.z);
  final double length = math.max(size.x, size.z);
  return width >= 2.5 && width <= 40 && length >= 8 && length <= 80;
}

StreetReading readStreet({
  required vm.Vector3 position,
  required List<StreetSpot> spots,
  required bool blocked,
}) {
  StreetSpot? nearestDoor;
  double doorBest = 1.7;
  StreetSpot? nearestPlace;
  double placeBest = 3.3;
  for (final StreetSpot spot in spots) {
    final double distance = distanceXZ(position, spot.position);
    if (spot.isDoor) {
      if (distance < doorBest) {
        doorBest = distance;
        nearestDoor = spot;
      }
      continue;
    }
    if (distance < placeBest) {
      placeBest = distance;
      nearestPlace = spot;
    }
  }
  final String fallback = blocked ? '巷墙边' : '巷子里';
  final String place = nearestDoor?.label ?? nearestPlace?.label ?? fallback;
  return StreetReading(place: place, doorId: nearestDoor?.id);
}

/// Bounds_Scene 是立方空物体。用它的局部缩放当半长，变到世界空间。
vm.Aabb3 worldBoxFromHalfExtents(vm.Matrix4 global, vm.Vector3 half) {
  vm.Aabb3? box;
  for (final double x in <double>[-half.x, half.x]) {
    for (final double y in <double>[-half.y, half.y]) {
      for (final double z in <double>[-half.z, half.z]) {
        final vm.Vector3 point = global.transform3(vm.Vector3(x, y, z));
        if (box == null) {
          box = vm.Aabb3.minMax(point.clone(), point.clone());
        } else {
          box.hullPoint(point);
        }
      }
    }
  }
  return box ?? vm.Aabb3();
}

vm.Vector3 positiveScaleOf(vm.Matrix4 transform) {
  final vm.Vector3 translation = vm.Vector3.zero();
  final vm.Quaternion rotation = vm.Quaternion.identity();
  final vm.Vector3 scale = vm.Vector3.zero();
  transform.decompose(translation, rotation, scale);
  return vm.Vector3(scale.x.abs(), scale.y.abs(), scale.z.abs());
}
