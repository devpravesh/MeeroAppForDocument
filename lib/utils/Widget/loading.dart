import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors.dart';

class LoadingBox extends StatefulWidget {
  const LoadingBox({super.key});

  @override
  State<LoadingBox> createState() => _LoadingBoxState();
}

class _LoadingBoxState extends State<LoadingBox> {
  Widget _getLoadingIndicator() {
    return const SizedBox(
      width: 32,
      height: 32,
      child: CustomCircularProgressIndicator(),
      // CircularProgressIndicator(
      //   // valueColor: ,
      //   // strokeWidth: 1,
      //   color: MLColors.green,
      // )
    );
  }

  Widget _getHeading() {
    return  Text(
      'Please wait …'.tr,
      style: const TextStyle(color: Colors.black, fontSize: 16),
      textAlign: TextAlign.center,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.blue.shade50,
      content: SizedBox(
        height: 50,
        child: Center(
          child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              // mainAxisSize: MainAxisSize.min,
              children: [
                _getLoadingIndicator(),
                const SizedBox(
                  width: 20,
                ),
                _getHeading(),
              ]),
        ),
      ),
    );
  }
}

class LoadingBackgroungBox extends StatelessWidget {
  const LoadingBackgroungBox({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: true,
      child: BackdropFilter(
          // blendMode: BlendMode.screen,
          filter: ImageFilter.blur(
            sigmaX: 2.5,
            sigmaY: 2.5,
          ),
          child: Center(
            child: SizedBox(
              // color: Colors.green,
              height: 170,
              width: 200,
              child: AlertDialog(
                content: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children:  [
                    const CustomCircularProgressIndicator(),
                    Text("Loading...".tr)
                  ],
                ),
              ),
            ),
          )),
    );
  }
}

class CustomCircularProgressIndicator extends StatefulWidget {
  final List<Color>? colors;
  final double strokeWidth;
  final double radius;

  const CustomCircularProgressIndicator({
    super.key,
    this.colors,
    this.strokeWidth = 6.0,
    this.radius = 20.0,
  });

  @override
  _CustomCircularProgressIndicatorState createState() =>
      _CustomCircularProgressIndicatorState();
}

class _CustomCircularProgressIndicatorState
    extends State<CustomCircularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: SizedBox(
        width: widget.radius * 2,
        height: widget.radius * 2,
        child: CustomPaint(
          painter: _CircularProgressPainter(
            colors: widget.colors ??
                [
                  MLColors.blue,
                  MLColors.green,
                ],
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final List<Color> colors;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.colors,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (int i = 0; i < colors.length; i++) {
      final progressStartAngle = (i * pi) / colors.length;
      final progressEndAngle = ((i - 1) * pi) / colors.length - (pi);

      progressPaint.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        progressStartAngle,
        progressEndAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_CircularProgressPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.strokeWidth != strokeWidth;
}
