import 'dart:math';
import 'package:flutter/material.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

enum MascotState { idle, jumping, bow, celebration, mistake }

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

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void didUpdateWidget(covariant KamzikMascotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) {
      if (widget.state == MascotState.jumping) {
        _jumpController.forward(from: 0);
      } else if (widget.state == MascotState.mistake) {
        _shakeController.forward(from: 0);
      }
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
      case MascotState.bow:
        return 'assets/mascot/bow.png';
      case MascotState.celebration:
        return 'assets/mascot/rare.png';
      case MascotState.mistake:
      case MascotState.jumping:
      case MascotState.idle:
        if (widget.state == MascotState.idle &&
            DateTime.now().second % 5 == 0) {
          return 'assets/mascot/blink.png';
        }
        return 'assets/mascot/idle.png';
    }
  }

  Widget _buildMascotImage() {
    final assetName = _getAssetForState();
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge(
            [_idleController, _jumpController, _shakeController]),
        builder: (context, child) {
          double dy = 0;
          double dx = 0;
          double scaleY = 1.0 + (_idleController.value * 0.05);
          double scaleX = 1.0;

          if (widget.state == MascotState.jumping) {
            final jumpValue = sin(_jumpController.value * pi);
            dy = -jumpValue * 40;
            scaleY = 1.0 + (jumpValue * 0.1);
            scaleX = 1.0 - (jumpValue * 0.1);
          } else if (widget.state == MascotState.mistake) {
            final shakeValue = sin(_shakeController.value * pi * 3);
            dx = shakeValue * 10;
          }

          return Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.scale(
              scaleX: scaleX,
              scaleY: scaleY,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          );
        },
        child: widget.showBadge
            ? Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFEF3C7),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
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
                child: ClipOval(
                  child: Padding(
                    padding: EdgeInsets.all(widget.size * 0.15),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Image.asset(
                        assetName,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.pets, size: 64, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              )
            : Image.asset(
                assetName,
                height: widget.size,
                width: widget.size,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.pets, size: 64, color: Colors.grey),
              ),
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
