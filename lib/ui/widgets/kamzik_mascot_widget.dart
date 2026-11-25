import 'dart:math';
import 'package:flutter/material.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

enum MascotState {
  idle,
  talking,
  thinking,
  jumping,
  bow,
  celebration,
  mistake,
  sleeping,
}

class KamzikMascotWidget extends StatefulWidget {
  final MascotState state;
  final String? speechText;
  final double size;
  final bool showBadge;

  const KamzikMascotWidget({
    super.key,
    this.state = MascotState.idle,
    this.speechText,
    this.size = 88,
    this.showBadge = true,
  });

  @override
  State<KamzikMascotWidget> createState() => _KamzikMascotWidgetState();
}

class _KamzikMascotWidgetState extends State<KamzikMascotWidget>
    with TickerProviderStateMixin {
  late AnimationController _idleController;
  late AnimationController _jumpController;
  late AnimationController _shakeController;
  int _breathCycle = 0;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )
      ..addStatusListener((s) {
        if (s == AnimationStatus.reverse) {
          _breathCycle++;
        }
      })
      ..repeat(reverse: true);

    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _triggerStateAnimation();
  }

  void _triggerStateAnimation() {
    if (widget.state == MascotState.jumping ||
        widget.state == MascotState.celebration ||
        widget.state == MascotState.talking ||
        widget.state == MascotState.bow) {
      _jumpController.forward(from: 0);
    } else if (widget.state == MascotState.mistake) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant KamzikMascotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) {
      _triggerStateAnimation();
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    _jumpController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  String _getAssetForState() {
    switch (widget.state) {
      case MascotState.idle:
        return 'assets/mascot/idle.png';
      case MascotState.talking:
      case MascotState.jumping:
        return 'assets/mascot/talking.png';
      case MascotState.thinking:
        return 'assets/mascot/thinking.png';
      case MascotState.bow:
        return 'assets/mascot/bow.png';
      case MascotState.celebration:
        return 'assets/mascot/rare.png';
      case MascotState.mistake:
        return 'assets/mascot/mistake.png';
      case MascotState.sleeping:
        return 'assets/mascot/sleeping.png';
    }
  }

  Widget _buildMascotImage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mascotColor =
        isDark ? const Color(0xFF5EEAD4) : context.themePrimary;
    final Color badgeBorderColor;
    if (widget.state == MascotState.celebration) {
      badgeBorderColor = const Color(0xFFF59E0B);
    } else if (widget.state == MascotState.mistake) {
      badgeBorderColor = const Color(0xFFEF4444).withValues(alpha: 0.7);
    } else {
      badgeBorderColor = isDark
          ? context.themePrimary.withValues(alpha: 0.4)
          : const Color(0xFFF59E0B).withValues(alpha: 0.4);
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge(
            [_idleController, _jumpController, _shakeController]),
        builder: (context, _) {
          final effectiveAsset = (widget.state == MascotState.idle &&
                  _breathCycle.isOdd &&
                  _idleController.value > 0.88)
              ? 'assets/mascot/blink.png'
              : _getAssetForState();

          double dy = 0;
          double dx = 0;
          double angle = 0;
          double scaleY = 1.0 +
              (_idleController.value *
                  (widget.state == MascotState.sleeping ? 0.03 : 0.05));
          double scaleX = 1.0;

          if (widget.state == MascotState.jumping ||
              widget.state == MascotState.celebration) {
            final jumpValue = sin(_jumpController.value * pi);
            dy = -jumpValue *
                (widget.state == MascotState.jumping ? 40 : 24);
            scaleY = 1.0 + (jumpValue * 0.1);
            scaleX = 1.0 - (jumpValue * 0.1);
          } else if (widget.state == MascotState.talking) {
            final nodValue = sin(_jumpController.value * pi * 2);
            dy = nodValue * 3.0;
            scaleY = 1.0 + (_idleController.value * 0.03);
          } else if (widget.state == MascotState.bow) {
            final dipValue = sin(_jumpController.value * pi);
            dy = dipValue * 6.0;
            angle = dipValue * 0.08;
          } else if (widget.state == MascotState.thinking) {
            angle = sin(_idleController.value * pi * 2) * 0.06;
          } else if (widget.state == MascotState.mistake) {
            final shakeValue = sin(_shakeController.value * pi * 3);
            dx = shakeValue * 10;
          }

          final Widget content = widget.showBadge
              ? LayoutBuilder(
                  builder: (context, constraints) {
                    final double effectiveSize =
                        (constraints.hasBoundedWidth &&
                                constraints.hasBoundedHeight)
                            ? min(
                                widget.size,
                                min(constraints.maxWidth,
                                    constraints.maxHeight),
                              )
                            : widget.size;
                    return Container(
                      width: effectiveSize,
                      height: effectiveSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? context.themePrimary.withValues(alpha: 0.16)
                            : const Color(0xFFFEF3C7),
                        border: Border.all(
                          color: badgeBorderColor,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(effectiveSize * 0.05),
                          child: ClipOval(
                            child: Image.asset(
                              effectiveAsset,
                              fit: BoxFit.contain,
                              alignment: Alignment.center,
                              gaplessPlayback: true,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                Icons.pets,
                                size: effectiveSize * 0.6,
                                color: mascotColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                )
              : Image.asset(
                  effectiveAsset,
                  height: widget.size,
                  width: widget.size,
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(Icons.pets, size: 64, color: mascotColor),
                );

          return Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.rotate(
              angle: angle,
              child: Transform.scale(
                scaleX: scaleX,
                scaleY: scaleY,
                alignment: Alignment.center,
                child: content,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.speechText == null) {
      return _buildMascotImage();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _buildMascotImage(),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: context.themeSurface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
            child: Text(
              widget.speechText!,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: context.themeTextPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
