// material_ui 尚未随当前 SDK 提供，继续使用 Flutter Material。
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'sandbox_providers.dart';

/// 单手能玩：左边摇杆，右边跳和动作，中间留给镜头。
class SandboxHud extends StatelessWidget {
  const SandboxHud({
    super.key,
    required this.status,
    required this.onStick,
    required this.onJump,
    required this.onEmote,
    required this.onToggleDoor,
    required this.onFaceMe,
    required this.onRespawn,
    required this.onOpenInspector,
  });

  final SandboxStatus status;
  final void Function(double x, double y) onStick;
  final VoidCallback onJump;
  final void Function(ChibiEmote emote) onEmote;
  final VoidCallback onToggleDoor;
  final VoidCallback onFaceMe;
  final VoidCallback onRespawn;
  final VoidCallback onOpenInspector;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: _Header(
                status: status,
                onFaceMe: onFaceMe,
                onRespawn: onRespawn,
                onOpenInspector: onOpenInspector,
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: _WalkJoystick(onChanged: onStick),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: _ActionCluster(
                status: status,
                onJump: onJump,
                onEmote: onEmote,
                onToggleDoor: onToggleDoor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.status,
    required this.onFaceMe,
    required this.onRespawn,
    required this.onOpenInspector,
  });

  final SandboxStatus status;
  final VoidCallback onFaceMe;
  final VoidCallback onRespawn;
  final VoidCallback onOpenInspector;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TinyButton(label: '资产校验', onPressed: onOpenInspector),
            const SizedBox(width: 8),
            _TinyButton(label: '看向我', onPressed: onFaceMe),
            const SizedBox(width: 8),
            _TinyButton(label: '回巷口', onPressed: onRespawn),
          ],
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xCC140C10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  status.place,
                  style: const TextStyle(
                    color: Color(0xFFF0C36A),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  status.action,
                  style: const TextStyle(
                    color: Color(0xFFF6EDE6),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (status.showHint) ...[
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xCC140C10),
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                MediaQuery.sizeOf(context).height < 520
                    ? '左摇杆走动，单指绕着看。'
                    : '他正看着你。左摇杆走进巷子，单指绕着看。\n空格跳，F 挥手，Q 转圈，E 欢呼，R 张望，C 蹲下。',
                style: const TextStyle(
                  color: Color(0xFFF6EDE6),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ActionCluster extends StatelessWidget {
  const _ActionCluster({
    required this.status,
    required this.onJump,
    required this.onEmote,
    required this.onToggleDoor,
  });

  final SandboxStatus status;
  final VoidCallback onJump;
  final void Function(ChibiEmote emote) onEmote;
  final VoidCallback onToggleDoor;

  @override
  Widget build(BuildContext context) {
    final bool crouched = status.action == '蹲着' || status.action == '猫着走';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (status.doorId != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TinyButton(
              label: status.doorOpen ? '把门带上' : '推开门',
              onPressed: onToggleDoor,
              filled: true,
            ),
          ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.end,
          children: [
            _EmoteChip(label: '挥手', onPressed: () => onEmote(ChibiEmote.wave)),
            _EmoteChip(label: '转圈', onPressed: () => onEmote(ChibiEmote.spin)),
            _EmoteChip(label: '欢呼', onPressed: () => onEmote(ChibiEmote.cheer)),
            _EmoteChip(label: '张望', onPressed: () => onEmote(ChibiEmote.look)),
            _EmoteChip(
              label: crouched ? '站起' : '蹲下',
              selected: crouched,
              onPressed: () => onEmote(ChibiEmote.crouch),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _JumpButton(onPressed: onJump),
      ],
    );
  }
}

class _WalkJoystick extends StatefulWidget {
  const _WalkJoystick({required this.onChanged});

  final void Function(double x, double y) onChanged;

  @override
  State<_WalkJoystick> createState() => _WalkJoystickState();
}

class _WalkJoystickState extends State<_WalkJoystick> {
  static const double _radius = 58;
  Offset _knob = Offset.zero;

  void _update(Offset local) {
    final Offset delta = local - const Offset(_radius, _radius);
    final double length = delta.distance;
    final Offset clamped = length <= _radius || length == 0
        ? delta
        : delta * (_radius / length);
    setState(() {
      _knob = clamped;
    });
    widget.onChanged(clamped.dx / _radius, -clamped.dy / _radius);
  }

  void _end() {
    setState(() {
      _knob = Offset.zero;
    });
    widget.onChanged(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (DragStartDetails details) => _update(details.localPosition),
      onPanUpdate: (DragUpdateDetails details) =>
          _update(details.localPosition),
      onPanEnd: (DragEndDetails details) => _end(),
      onPanCancel: _end,
      child: SizedBox(
        width: _radius * 2,
        height: _radius * 2,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: _radius * 2,
              height: _radius * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x66140C10),
                border: Border.all(color: const Color(0xFFF0C36A), width: 1.4),
              ),
            ),
            Transform.translate(
              offset: _knob,
              child: Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE23B32),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JumpButton extends StatelessWidget {
  const _JumpButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFE23B32),
        ),
        child: const Text(
          '跳',
          style: TextStyle(
            color: Color(0xFFFFF8F4),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _EmoteChip extends StatelessWidget {
  const _EmoteChip({
    required this.label,
    required this.onPressed,
    this.selected = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        constraints: const BoxConstraints(minWidth: 52, minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE23B32) : const Color(0xCC140C10),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFF0C36A)),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFFF6EDE6), fontSize: 13),
        ),
      ),
    );
  }
}

class _TinyButton extends StatelessWidget {
  const _TinyButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: filled ? const Color(0xFFE23B32) : const Color(0xCC140C10),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFFF6EDE6), fontSize: 13),
        ),
      ),
    );
  }
}
