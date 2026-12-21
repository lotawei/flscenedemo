import 'package:flscenedemo/sandbox/street_limits.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart' as vm;

void main() {
  test('出生点留在巷道里', () {
    final vm.Vector3 spawn = vm.Vector3(2.7, -3.2, -8);
    final vm.Aabb3 block = vm.Aabb3.minMax(
      vm.Vector3(-2, -6, -14),
      vm.Vector3(8, 2, 10),
    );
    final StreetLimits limits = deriveStreetLimits(block: block, spawn: spawn);
    expect(limits.groundY, spawn.y);
    expect(limits.minX, lessThanOrEqualTo(spawn.x));
    expect(limits.maxX, greaterThanOrEqualTo(spawn.x));
    expect(limits.minZ, lessThanOrEqualTo(spawn.z));
    expect(limits.maxZ, greaterThanOrEqualTo(spawn.z));
    final vm.Vector3 clamped = limits.clamp(vm.Vector3(100, 1, 100));
    expect(clamped.x, closeTo(limits.maxX, 0.001));
    expect(clamped.z, closeTo(limits.maxZ, 0.001));
    expect(clamped.y, 1);
  });

  test('没有包围盒时沿路中心给一条直巷', () {
    final vm.Vector3 spawn = vm.Vector3(1, 2, 3);
    final StreetLimits limits = deriveStreetLimits(block: null, spawn: spawn);
    expect(limits.minX, 1 - 2.8);
    expect(limits.maxX, 1 + 2.8);
    expect(limits.minZ, 3 - 2.2);
    expect(limits.maxZ, 3 + 18);
    expect(limits.groundY, 2);
  });

  test('靠近门时文案让位给门', () {
    final List<StreetSpot> spots = <StreetSpot>[
      StreetSpot(
        id: 'Door_S_01',
        position: vm.Vector3(0, 0, 0),
        label: '南边铺门',
        isDoor: true,
      ),
      StreetSpot(
        id: 'POI_WineShop',
        position: vm.Vector3(0.4, 0, 0.2),
        label: '晓风酒馆',
        isDoor: false,
      ),
    ];
    final StreetReading reading = readStreet(
      position: vm.Vector3(0.2, 0, 0.1),
      spots: spots,
      blocked: false,
    );
    expect(reading.doorId, 'Door_S_01');
    expect(reading.place, '南边铺门');
  });

  test('撞上边界时没有兴趣点就停在巷墙边', () {
    final StreetReading reading = readStreet(
      position: vm.Vector3(0, 0, 0),
      spots: const <StreetSpot>[],
      blocked: true,
    );
    expect(reading.doorId, isNull);
    expect(reading.place, '巷墙边');
  });
}
