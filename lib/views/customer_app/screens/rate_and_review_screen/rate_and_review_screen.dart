import '../../../../utils/app_imports.dart';
import 'rate_and_review_screen_controller.dart';

class RateAndReviewScreen extends StatefulWidget {
  final String agentKey;
  final int? rate;
  final String? comment;
  const RateAndReviewScreen({
    super.key,
    required this.agentKey,
    this.rate,
    this.comment,
  });

  @override
  State<RateAndReviewScreen> createState() => _RateAndReviewScreenState();
}

class _RateAndReviewScreenState extends State<RateAndReviewScreen> {
  late RateAndReviewScreenController _con;

  @override
  void initState() {
    super.initState();
    _con = Get.put(
      RateAndReviewScreenController(
        agentKey: widget.agentKey,
        rate: widget.rate,
        comment: widget.comment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: const CustomAppbar(title: 'Rate & Review'),
      body: _con.rating.value > 5
          ? ApiErrorWidget()
          : Obx(
              () => ListView(
                padding: const EdgeInsets.all(
                  AppDimentions.defaultScreenPadding,
                ),
                children: [
                  const SizedBox(height: 12),

                  AppContainer(
                    borderColor: AppColors.hint,
                    margin: EdgeInsets.only(bottom: 10),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.star_rounded,
                            size: 34,
                            color: orange,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'How was your experience?',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your feedback helps us improve our service.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Interactive stars
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final star = index + 1;
                            final selected = star <= _con.rating.value;

                            return IconButton(
                              onPressed: () {
                                setState(() => _con.rating.value = star);
                              },
                              iconSize: 42,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              constraints: const BoxConstraints(),
                              icon: Icon(
                                selected
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: selected
                                    ? Colors.amber.shade700
                                    : colors.outline,
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 12),

                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            _con.rating.value == 0
                                ? ''
                                : _valueLabels[_con.rating.value - 1],
                            key: ValueKey(_con.rating.value),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: _con.rating.value == 0
                                  ? colors.onSurfaceVariant
                                  : colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        Text(
                          'Tell us what you liked or what we could do better.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),

                        AppTextfield(
                          radiusVal: AppDimentions.boxRadiusXS,
                          hintText: 'Share your experience here...',
                          controller: _con.reviewController,
                          minLines: 3,
                          maxLines: 5,
                          capitalization: TextCapitalization.sentences,
                          inputType: TextInputType.multiline,
                          inputAction: TextInputAction.newline,
                          bottomPad: 0,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Submit button
                  CustomButton(
                    text: 'Submit Review',
                    onTap: () => _con.onSubmitted(),
                  ),

                  heightSpace100,
                ],
              ),
            ),
    );
  }
}

final List<String> _valueLabels = [
  'Poor',
  'Fair',
  'Good',
  'Very Good',
  'Excellent',
];
