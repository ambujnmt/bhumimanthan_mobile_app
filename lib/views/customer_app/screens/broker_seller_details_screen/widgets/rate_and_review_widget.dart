import 'package:bhumi_manthan/views/customer_app/screens/broker_seller_details_screen/broker_seller_details_screen_controller.dart';
import 'package:bhumi_manthan/views/customer_app/screens/rate_and_review_screen/rate_and_review_screen.dart';

import '../../../models/agent_data_model.dart';
import '../../../../../utils/app_imports.dart';

class RateAndReviewWidget extends StatefulWidget {
  const RateAndReviewWidget({super.key});

  @override
  State<RateAndReviewWidget> createState() => _RateAndReviewWidgetState();
}

class _RateAndReviewWidgetState extends State<RateAndReviewWidget> {
  final _con = Get.find<BrokerSellerDetailsScreenController>();

  AgentReviewModel? review;

  // final userRating = 0.obs;
  final rating = 0.obs;

  String comment = 'dfjdifoj sddsfdsf dsfdsfds fds fsd ';

  @override
  void initState() {
    super.initState();
    review = _con.data.value?.myReview;
    if (review != null) {
      rating(review!.rating);
      comment = review?.review ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return review == null
        ? Obx(
            () => AppContainer(
              borderRadius: 0,
              border: Border(top: BorderSide(color: AppColors.hint)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText.kText(
                    'How was your experience?',
                    size: 16,
                    align: TextAlign.center,
                    weight: FontWeight.bold,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your feedback helps us improve our service.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  heightSpace15,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      final selected = star <= rating.value;

                      return IconButton(
                        onPressed: () async {
                          rating(star);
                          await waitForMilliSec(150);
                          Get.to(
                            () => RateAndReviewScreen(
                              agentKey: _con.data.value!.agent!.key!,
                              rate: rating.value,
                            ),
                          );
                          await waitForMilliSec(70);
                          rating(0);
                        },
                        iconSize: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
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
                ],
              ),
            ),
          )
        : AppContainer(
            borderRadius: 0,
            border: Border(top: BorderSide(color: AppColors.hint)),
            margin: EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IgnorePointer(
                  ignoring: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How was your experience?',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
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
                      heightSpace15,

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          final star = index + 1;
                          final selected = star <= rating.value;

                          return IconButton(
                            onPressed: () {
                              setState(() => rating.value = star);
                            },
                            iconSize: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 3),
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

                      if (comment.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        AppContainer(
                          borderRadius: AppDimentions.boxRadiusXXS,
                          width: Get.width,
                          borderColor: grey.shade200,
                          child: CustomText.kText(comment, lines: null),
                        ),
                      ],
                    ],
                  ),
                ),
                heightSpace15,
                Center(
                  child: OutlinedButton(
                    onPressed: () => Get.to(
                      () => RateAndReviewScreen(
                        agentKey: _con.data.value!.agent!.key!,
                        rate: review?.rating ?? 0,
                        comment: review?.review ?? '',
                      ),
                    ),

                    child: CustomText.kText('Edit Your Feedback'),
                  ),
                ),
              ],
            ),
          );
  }
}
