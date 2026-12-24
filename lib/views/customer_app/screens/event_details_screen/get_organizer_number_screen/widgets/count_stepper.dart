import '../../../../../../utils/app_imports.dart';

/// Up and down arrows to change a count, by a tap on an arrow or by a swipe up
/// or down over them. Reports +1 or -1 for every step.
class CountStepper extends StatefulWidget {
  final void Function(int change) onStep;
  const CountStepper({super.key, required this.onStep});

  @override
  State<CountStepper> createState() => _CountStepperState();
}

class _CountStepperState extends State<CountStepper> {
  /// Distance to swipe for one step.
  static const _stepDistance = 14.0;

  /// Swiped distance not yet turned into a step. Up is positive.
  double _swiped = 0;

  void _onSwipe(DragUpdateDetails details) {
    _swiped -= details.delta.dy;
    while (_swiped.abs() >= _stepDistance) {
      final change = _swiped > 0 ? 1 : -1;
      _swiped -= change * _stepDistance;
      widget.onStep(change);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (_) => _swiped = 0,
      onVerticalDragUpdate: _onSwipe,
      child: SizedBox(
        width: 44,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _arrow(Icons.keyboard_arrow_up_rounded, 'Increase', 1),
            _arrow(Icons.keyboard_arrow_down_rounded, 'Decrease', -1),
          ],
        ),
      ),
    );
  }

  Widget _arrow(IconData icon, String label, int change) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.onStep(change),
      child: SizedBox(
        width: 44,
        height: 22,
        child: Icon(
          icon,
          size: 22,
          color: AppColors.secondary,
          semanticLabel: label,
        ),
      ),
    );
  }
}
