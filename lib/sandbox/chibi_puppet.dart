import 'dart:math' as math;

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'chibi_avatar.dart';
import 'sandbox_providers.dart';
import 'street_limits.dart';

typedef ChibiReport =
    void Function(String place, String action, String? doorId);

/// 每帧读 [PlayIntent]，推动角色，并摆出手插袋、走、跳、挥手这些姿势。
class ChibiPuppet extends Component {
  ChibiPuppet({
    required this.rig,
    required this.intent,
    required this.limits,
    required this.spots,
    required vm.Vector3 spawn,
    required this.camera,
    required this.introYaw,
    required this.onReport,
  }) : _spawn = spawn.clone(),
       _position = spawn.clone(),
       _yaw = introYaw {
    _applyRoot();
  }

  final ChibiRig rig;
  final PlayIntent intent;
  final StreetLimits limits;
  final List<StreetSpot> spots;
  final FollowCameraController camera;
  final double introYaw;
  final ChibiReport onReport;
  final vm.Vector3 _spawn;
  final vm.Vector3 _position;

  double _yaw;
  double _vy = 0;
  double _time = 0;
  double _phase = 0;
  double _spin = 0;
  double _emoteLeft = 0;
  double _emoteDuration = 0;
  int _seenJump = 0;
  int _seenEmote = 0;
  int _airJumps = 0;
  bool _grounded = true;
  bool _crouching = false;
  ChibiEmote _emote = ChibiEmote.none;
  String _lastPlace = '';
  String _lastAction = '';
  String? _lastDoor;

  void faceYaw(double yaw) {
    _yaw = yaw;
    _applyRoot();
  }

  void respawn() {
    _position.setFrom(_spawn);
    _vy = 0;
    _grounded = true;
    _yaw = introYaw;
    _spin = 0;
    _emote = ChibiEmote.none;
    _emoteLeft = 0;
    _crouching = false;
    _airJumps = 0;
    _applyRoot();
  }

  @override
  void update(double deltaSeconds) {
    final double dt = _stepSeconds(deltaSeconds);
    if (dt == 0) {
      return;
    }
    _time += dt;
    _readEmote();
    _readJump();
    final vm.Vector3 wish = _wishDirection();
    final double analog = math.min(wish.length, 1);
    final bool running = analog > 0.72 && !_crouching && _grounded;
    _integrate(dt, wish, analog, running);
    _pose(analog, running);
    _report(analog);
  }

  void _readEmote() {
    if (intent.emoteSerial == _seenEmote) {
      return;
    }
    _seenEmote = intent.emoteSerial;
    if (intent.emote == ChibiEmote.crouch) {
      _crouching = !_crouching;
      _emote = ChibiEmote.none;
      return;
    }
    if (intent.emote == ChibiEmote.none) {
      return;
    }
    _crouching = false;
    _emote = intent.emote;
    _emoteDuration = _duration(intent.emote);
    _emoteLeft = _emoteDuration;
  }

  void _readJump() {
    if (intent.jumpSerial == _seenJump) {
      return;
    }
    _seenJump = intent.jumpSerial;
    if (_grounded) {
      _vy = 5.1;
      _grounded = false;
      _crouching = false;
      _airJumps = 0;
      return;
    }
    if (_airJumps < 1) {
      _vy = 4.3;
      _airJumps += 1;
    }
  }

  vm.Vector3 _wishDirection() {
    final vm.Vector3 forward = camera.forward;
    final vm.Vector3 right = camera.right;
    return right * intent.moveX + forward * intent.moveY;
  }

  void _integrate(double dt, vm.Vector3 wish, double analog, bool running) {
    final vm.Vector3 direction = wish.length > 1e-5
        ? wish.normalized()
        : vm.Vector3.zero();
    if (analog > 0.18) {
      final double target = math.atan2(direction.x, direction.z);
      final double delta = _wrapPi(target - _yaw);
      final double maxStep = 11 * dt;
      _yaw += clampDouble(delta, -maxStep, maxStep);
    }
    final double speed = _crouching ? 0.9 : (running ? 3.35 : 1.75);
    final double control = _grounded ? 1 : 0.7;
    final vm.Vector3 step = direction * (speed * analog * control * dt);
    final vm.Vector3 next = _position + step;
    final vm.Vector3 clamped = limits.clamp(
      vm.Vector3(next.x, _position.y, next.z),
    );
    _blocked = (next.x - clamped.x).abs() + (next.z - clamped.z).abs() > 0.02;
    _position.setFrom(clamped);
    _vy += _gravity * dt;
    _position.y += _vy * dt;
    if (_position.y <= limits.groundY) {
      _position.y = limits.groundY;
      _vy = 0;
      _grounded = true;
      _airJumps = 0;
    } else {
      _grounded = false;
    }
    if (_emoteLeft > 0) {
      _emoteLeft -= dt;
      if (_emote == ChibiEmote.spin) {
        final double span = _emoteDuration <= 0 ? 1 : _emoteDuration;
        _spin = (1 - _emoteLeft / span) * math.pi * 2;
      }
      if (_emoteLeft <= 0) {
        _emote = ChibiEmote.none;
        _spin = 0;
      }
    }
    if (analog > 0.05) {
      _phase += dt * (running ? 11 : 7.2);
    }
    _applyRoot();
  }

  bool _blocked = false;

  void _applyRoot() {
    rig.root.position = _position.clone();
    rig.root.rotation = vm.Quaternion.axisAngle(
      vm.Vector3(0, 1, 0),
      _yaw + _spin,
    );
  }

  void _pose(double analog, bool running) {
    final double breathe = math.sin(_time * 2.1) * 0.012;
    final double bob = analog > 0.05 ? math.sin(_phase * 2).abs() * 0.035 : 0;
    final double crouchScale = _crouching ? 0.72 : 1;
    final double stretch = !_grounded && _vy > 0 ? 1.06 : 1;
    rig.pose.position = vm.Vector3(0, bob, 0);
    rig.pose.scale = vm.Vector3(
      1 + breathe,
      crouchScale * stretch - breathe,
      1 + breathe,
    );
    final double swing = analog > 0.05
        ? math.sin(_phase) * (running ? 0.78 : 0.5)
        : 0;
    final double walk = analog.clamp(0, 1).toDouble();
    _poseLegs(swing, walk);
    _poseArms(swing, walk);
    _poseHead();
    final double lift = _position.y - limits.groundY;
    rig.shadow.position = vm.Vector3(0, -lift + 0.03, 0);
    final double spread = 1.15 + lift * 0.12;
    rig.shadow.scale = vm.Vector3(spread, 0.05, spread);
  }

  void _poseLegs(double swing, double walk) {
    final double tuck = _grounded ? 0 : (_vy > 0 ? -0.45 : 0.4);
    final double crouchBend = _crouching ? 0.45 : 0;
    rig.legLeft.rotation = _tilt(swing * walk + tuck + crouchBend, 0);
    rig.legRight.rotation = _tilt(-swing * walk + tuck + crouchBend, 0);
  }

  void _poseArms(double swing, double walk) {
    final double pocket = 1 - walk;
    double leftX = -1.05 * pocket - swing * 0.65 * walk;
    double rightX = -1.05 * pocket + swing * 0.65 * walk;
    double leftZ = 0.5 * pocket;
    double rightZ = -0.5 * pocket;
    if (!_grounded && _emote != ChibiEmote.wave && _emote != ChibiEmote.cheer) {
      leftX = -0.35;
      rightX = -0.35;
      leftZ = 0.9;
      rightZ = -0.9;
    }
    if (_emote == ChibiEmote.wave) {
      rightX = -2.55 + math.sin(_time * 8) * 0.38;
      rightZ = -0.15;
    } else if (_emote == ChibiEmote.cheer) {
      leftX = -2.65;
      rightX = -2.65;
      leftZ = 0.4;
      rightZ = -0.4;
    } else if (_emote == ChibiEmote.spin) {
      leftX = -0.25;
      rightX = -0.25;
      leftZ = 1.15;
      rightZ = -1.15;
    }
    rig.armLeft.rotation = _tilt(leftX, leftZ);
    rig.armRight.rotation = _tilt(rightX, rightZ);
  }

  void _poseHead() {
    double nod = math.sin(_time * 1.5) * 0.04;
    if (_emote == ChibiEmote.look) {
      nod = -0.55;
    } else if (_emote == ChibiEmote.wave) {
      nod = 0.12;
    } else if (!_grounded) {
      nod = -0.18;
    }
    rig.head.rotation = vm.Quaternion.axisAngle(vm.Vector3(1, 0, 0), nod);
  }

  void _report(double analog) {
    final StreetReading reading = readStreet(
      position: _position,
      spots: spots,
      blocked: _blocked && analog > 0.2,
    );
    final String action = _actionLabel(analog);
    if (reading.place == _lastPlace &&
        action == _lastAction &&
        reading.doorId == _lastDoor) {
      return;
    }
    _lastPlace = reading.place;
    _lastAction = action;
    _lastDoor = reading.doorId;
    onReport(reading.place, action, reading.doorId);
  }

  String _actionLabel(double analog) {
    if (!_grounded) {
      return '跳起来';
    }
    if (_emote == ChibiEmote.wave) {
      return '挥手';
    }
    if (_emote == ChibiEmote.spin) {
      return '转圈';
    }
    if (_emote == ChibiEmote.cheer) {
      return '欢呼';
    }
    if (_emote == ChibiEmote.look) {
      return '张望';
    }
    if (_crouching && analog > 0.08) {
      return '猫着走';
    }
    if (_crouching) {
      return '蹲着';
    }
    if (analog > 0.72) {
      return '跑起来';
    }
    if (analog > 0.08) {
      return '逛着';
    }
    return '站着';
  }

  double _duration(ChibiEmote emote) {
    switch (emote) {
      case ChibiEmote.wave:
        return 2.4;
      case ChibiEmote.spin:
        return 1.45;
      case ChibiEmote.cheer:
        return 2;
      case ChibiEmote.look:
        return 1.8;
      case ChibiEmote.crouch:
      case ChibiEmote.none:
        return 0;
    }
  }

  double _stepSeconds(double dt) {
    if (!dt.isFinite || dt <= 0) {
      return 0;
    }
    if (dt > 0.05) {
      return 0.05;
    }
    return dt;
  }

  double _wrapPi(double angle) {
    double value = angle;
    while (value > math.pi) {
      value -= math.pi * 2;
    }
    while (value < -math.pi) {
      value += math.pi * 2;
    }
    return value;
  }
}

vm.Quaternion _tilt(double x, double z) {
  final vm.Quaternion pitch = vm.Quaternion.axisAngle(vm.Vector3(1, 0, 0), x);
  final vm.Quaternion roll = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), z);
  return roll * pitch;
}

const double _gravity = -13;
