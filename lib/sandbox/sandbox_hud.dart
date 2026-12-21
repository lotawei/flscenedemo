// material_ui 尚未随当前 SDK 提供，继续使用 Flutter Material。
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'sandbox_providers.dart';

const Color _ink = Color(0xE6141012);
const Color _cream = Color(0xFFF7F1EA);
const Color _red = Color(0xFFD6453A);
const Color _blush = Color(0xFFF0C2B4);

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
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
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
              child: SizedBox(
                width: 228,
                child: _ActionCluster(
                  status: status,
                  onJump: onJump,
                  onEmote: onEmote,
                  onToggleDoor: onToggleDoor,
                ),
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
    final bool shortScreen = MediaQuery.sizeOf(context).height < 520;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: _ink,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TextAction(label: '资产校验', onPressed: onOpenInspector),
                _TextAction(label: '看向我', onPressed: onFaceMe),
                _TextAction(label: '回巷口', onPressed: onRespawn),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: _ink,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  status.place,
                  style: const TextStyle(
                    color: _cream,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  status.action,
                  style: const TextStyle(color: _blush, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (status.showHint) ...[
          const SizedBox(height: 8),
          Text(
            shortScreen ? '左摇杆走动，单指绕着看' : '他正看着你。左摇杆走进巷子，单指绕着看',
            style: const TextStyle(color: Color(0xCCF7F1EA), fontSize: 12),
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
            padding: const EdgeInsets.only(bottom: 10),
            child: _DoorButton(
              label: status.doorOpen ? '把门带上' : '推开门',
              onPressed: onToggleDoor,
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: _ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: [
                _EmoteChip(
                  label: '挥手',
                  onPressed: () => onEmote(ChibiEmote.wave),
                ),
                _EmoteChip(
                  label: '转圈',
                  onPressed: () => onEmote(ChibiEmote.spin),
                ),
                _EmoteChip(
                  label: '欢呼',
                  onPressed: () => onEmote(ChibiEmote.cheer),
                ),
                _EmoteChip(
                  label: '张望',
                  onPressed: () => onEmote(ChibiEmote.look),
                ),
                _EmoteChip(
                  label: crouched ? '站起' : '蹲下',
                  selected: crouched,
                  onPressed: () => onEmote(ChibiEmote.crouch),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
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
  static const double _radius = 62;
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
                color: _ink,
                border: Border.all(color: const Color(0x66F7F1EA), width: 1),
              ),
            ),
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x33F7F1EA)),
              ),
            ),
            Transform.translate(
              offset: _knob,
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _red,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x66D6453A),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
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
        width: 78,
        height: 78,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _red,
          border: Border.all(color: const Color(0x66F7F1EA), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55D6453A),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: const Text(
          '跳',
          style: TextStyle(
            color: _cream,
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
        constraints: const BoxConstraints(minWidth: 48, minHeight: 34),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _red : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(label, style: const TextStyle(color: _cream, fontSize: 13)),
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(label, style: const TextStyle(color: _cream, fontSize: 13)),
      ),
    );
  }
}

class _DoorButton extends StatelessWidget {
  const _DoorButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _red,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: _cream,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
