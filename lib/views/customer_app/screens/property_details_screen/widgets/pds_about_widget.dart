import 'package:bhumi_manthan/views/customer_app/screens/property_details_screen/property_details_screen_controller.dart';

import '../../../../../utils/app_imports.dart';
import '../../../../widgets/html_content.dart';

class PdsAboutWidget extends StatelessWidget {
  const PdsAboutWidget({super.key, required this.con});
  final PropertyDetailsScreenController con;
  @override
  Widget build(BuildContext context) {
    return SectionWidget(
      title: 'About Property',
      padding: EdgeInsets.zero,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExpandableContent(
            collapsedHeight: 160,
            child: HtmlContent(data: con.data.value!.description),
          ),
          // ExpandableText(
          //   text: con.data.value!.description,
          //   // 'Experience elevated living at DLF The Arbour, a spacious four-bedroom residence designed around light, privacy and garden views. The apartment features expansive living spaces, floor-to-ceiling glazing, premium finishes and generous balconies. Located just off Golf Course Extension Road, it offers easy access to leading schools, hospitals, business districts and everyday conveniences.',
          //   maxLines: 5,
          //   align: TextAlign.left,
          // ),
        ],
      ),
    );
  }
}

class ExpandableContent extends StatefulWidget {
  final Widget child;
  final double collapsedHeight;
  final double fadeHeight; // neeche kitne pixel me fade ho
  final String moreText;
  final String lessText;

  const ExpandableContent({
    super.key,
    required this.child,
    this.collapsedHeight = 150,
    this.fadeHeight = 56,
    this.moreText = 'Show more',
    this.lessText = 'Show less',
  });

  @override
  State<ExpandableContent> createState() => _ExpandableContentState();
}

class _ExpandableContentState extends State<ExpandableContent> {
  final _contentKey = GlobalKey();
  bool _expanded = false;
  bool _overflows = false;

  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant ExpandableContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleMeasure();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final height = _contentKey.currentContext?.size?.height;
    if (height == null) return;

    final overflows = height > widget.collapsedHeight + 1;
    if (overflows != _overflows) {
      setState(() => _overflows = overflows);
    }
  }

  @override
  Widget build(BuildContext context) {
    final limited = _overflows && !_expanded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: TweenAnimationBuilder<double>(
            // 1 = fade poora, 0 = fade nahi
            tween: Tween(end: limited ? 1.0 : 0.0),
            duration: const Duration(milliseconds: 250),
            builder: (context, fade, child) {
              if (fade == 0) return child!; // fade ki zaroorat nahi

              return ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) {
                  final start =
                      ((bounds.height - widget.fadeHeight) / bounds.height)
                          .clamp(0.0, 1.0);

                  return LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black,
                      Colors.black,
                      Colors.black.withValues(alpha: 1 - fade),
                    ],
                    stops: [0, start, 1],
                  ).createShader(bounds);
                },
                child: child,
              );
            },
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: limited ? widget.collapsedHeight : double.infinity,
              ),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: NotificationListener<SizeChangedLayoutNotification>(
                  onNotification: (_) {
                    _scheduleMeasure();
                    return true;
                  },
                  child: SizeChangedLayoutNotifier(
                    child: KeyedSubtree(key: _contentKey, child: widget.child),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_overflows)
          TextButton.icon(
            iconAlignment: IconAlignment.end,
            onPressed: () => setState(() => _expanded = !_expanded),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            label: CustomText.kText(
              _expanded ? widget.lessText : widget.moreText,
              color: AppColors.primary,
            ),
            icon: Icon(
              _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: AppColors.primary,
              size: 23,
            ),
          ),
      ],
    );
  }
}

// class ExpandableContent extends StatefulWidget {
//   final Widget child;
//   final double collapsedHeight;
//   final String moreText;
//   final String lessText;

//   const ExpandableContent({
//     super.key,
//     required this.child,
//     this.collapsedHeight = 150,
//     this.moreText = 'Show more',
//     this.lessText = 'Show less',
//   });

//   @override
//   State<ExpandableContent> createState() => _ExpandableContentState();
// }

// class _ExpandableContentState extends State<ExpandableContent> {
//   final _contentKey = GlobalKey();
//   bool _expanded = false;
//   bool _overflows = false;

//   @override
//   void initState() {
//     super.initState();
//     _scheduleMeasure();
//   }

//   @override
//   void didUpdateWidget(covariant ExpandableContent oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     _scheduleMeasure(); // description badli to dobara naapo
//   }

//   void _scheduleMeasure() {
//     WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
//   }

//   void _measure() {
//     if (!mounted) return;
//     final height = _contentKey.currentContext?.size?.height;
//     if (height == null) return;

//     final overflows = height > widget.collapsedHeight + 1;
//     if (overflows != _overflows) {
//       setState(() => _overflows = overflows);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final limited = _overflows && !_expanded;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AnimatedSize(
//           duration: const Duration(milliseconds: 250),
//           curve: Curves.easeInOut,
//           alignment: Alignment.topCenter,
//           child: ConstrainedBox(
//             constraints: BoxConstraints(
//               maxHeight: limited ? widget.collapsedHeight : double.infinity,
//             ),
//             // SingleChildScrollView: child ko poori height milti hai,
//             // par dikhta sirf maxHeight tak hai
//             child: SingleChildScrollView(
//               physics: const NeverScrollableScrollPhysics(),
//               child: NotificationListener<SizeChangedLayoutNotification>(
//                 onNotification: (_) {
//                   _scheduleMeasure(); // images load hone pe height badle to
//                   return true;
//                 },
//                 child: SizeChangedLayoutNotifier(
//                   child: KeyedSubtree(key: _contentKey, child: widget.child),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         if (_overflows)
//           TextButton.icon(
//             iconAlignment: IconAlignment.end,
//             onPressed: () => setState(() => _expanded = !_expanded),
//             style: TextButton.styleFrom(
//               padding: EdgeInsets.zero,
//               minimumSize: const Size(0, 32),
//               tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//             ),
//             label: CustomText.kText(
//               _expanded ? widget.lessText : widget.moreText,
//               color: AppColors.primary,
//             ),
//             icon: Icon(
//               _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
//               color: AppColors.primary,
//               size: 23,
//             ),
//           ),
//       ],
//     );
//   }
// }

class ExpandableText extends StatefulWidget {
  final String text;
  final int maxLines;
  final TextAlign? align;
  final TextStyle? style;

  const ExpandableText({
    super.key,
    required this.text,
    this.maxLines = 3,
    this.style,
    this.align,
  });

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool isExpanded = false;
  bool isOverflowing = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Get.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final textPainter = TextPainter(
                text: TextSpan(
                  text: widget.text,
                  style: widget.style ?? CustomText.kTextStyle(),
                ),
                maxLines: widget.maxLines,
                textAlign: widget.align ?? TextAlign.start,
                textDirection: Directionality.of(context),
              )..layout(maxWidth: constraints.maxWidth);

              isOverflowing = textPainter.didExceedMaxLines;

              return CustomText.kText(
                widget.text,
                size: 16,
                align: widget.align,
                color: AppColors.subtitle,
                lines: isExpanded ? null : widget.maxLines,
                textOverFlow: isExpanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: widget.style,
              );
            },
          ),
          if (isOverflowing)
            GestureDetector(
              onTap: () {
                setState(() {
                  isExpanded = !isExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    CustomText.kText(
                      isExpanded ? 'Show less' : 'Show more',
                      color: AppColors.primary,
                      size: 14,
                      weight: FontWeight.bold,
                    ),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
