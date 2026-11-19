import 'dart:async';

import 'package:material_ui/material_ui.dart';

class CountdownTimer extends StatefulWidget {
  final int seconds;
  final int threshold;
  final VoidCallback? onThreshold;
  final VoidCallback? onFinished;
  final TextStyle? textStyle;
  final TextAlign? textAlign;

  const CountdownTimer({
    super.key,
    required this.seconds,
    this.threshold = 0,
    this.onThreshold,
    this.onFinished,
    this.textStyle,
    this.textAlign,
  });

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  Timer? _timer;
  late int _remainingSeconds;
  bool _thresholdReached = false;

  @override
  void initState() {
    super.initState();

    _remainingSeconds = widget.seconds;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 0) {
        _timer?.cancel();
        return;
      }

      setState(() {
        _remainingSeconds--;
      });

      if (!_thresholdReached && _remainingSeconds <= widget.threshold) {
        _thresholdReached = true;
        widget.onThreshold?.call();
      }

      if (_remainingSeconds == 0) {
        _timer?.cancel();
        widget.onFinished?.call();
      }
    });
  }

  String get _time {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(_time, style: widget.textStyle, textAlign: widget.textAlign);
  }
}
