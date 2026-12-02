import '../../../../utils/app_imports.dart';
import '../property_details_screen_controller.dart';

class PdsSellerWidget extends StatelessWidget {
  const PdsSellerWidget({super.key, required this.con});
  final PropertyDetailsScreenController con;

  @override
  Widget build(BuildContext context) {
    return SectionWidget(
      title: 'Agent/Seller Information',
      padding: EdgeInsets.zero,
      content: Column(
        children: [
          AppContainer(
            color: fromHex('f3f7fc'),
            child: Row(
              children: [
                AppContainer(
                  height: 64,
                  width: 64,
                  clip: Clip.hardEdge,
                  padding: EdgeInsets.zero,
                  shape: BoxShape.circle,
                  child: con.data.value!.agentImage == null
                      ? Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Image.asset(Images.userIcon),
                        )
                      : AppNetworkImage(
                          imgUrl: con.data.value!.agentImage,

                          fit: BoxFit.cover,
                        ),
                ),
                widthSpace10,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: CustomText.kText(
                              con.data.value?.agentName ??
                                  con.data.value!.creator.name,
                              size: 16,
                              weight: FontWeight.bold,
                            ),
                          ),
                          if (con.data.value!.agentVerified) ...[
                            widthSpace7,
                            AppContainer(
                              borderRadius: 100,
                              hideShadow: true,
                              borderColor: transparent,
                              color: green.withValues(alpha: .15),
                              padding: EdgeInsets.symmetric(
                                vertical: AppDimentions.screenPaddingXXS,
                                horizontal: AppDimentions.screenPaddingXS,
                              ),
                              child: CustomText.kText(
                                'Verified',
                                color: green,
                                size: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                      heightSpace4,
                      if (con.data.value?.agentName != null &&
                          con.data.value?.agentPhone != null)
                        CustomText.kText(
                          '${con.data.value!.agentType} · ${con.data.value!.agentExperience} experience',
                          size: 14,
                          color: AppColors.subtitle,
                        )
                      else if (con.data.value?.creator.role == 'super_admin')
                        CustomText.kText(
                          'Admin',
                          size: 14,
                          color: AppColors.subtitle,
                        ),
                      heightSpace10,
                      Obx(
                        () => CustomText.kText(
                          con.agentNumber.value == null
                              ? maskPhone(con.data.value!.agentPhone)
                              : con.agentNumber.value ?? 'Number Unavailable',
                          size: 14,
                          color: AppColors.subtitle,
                          weight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          heightSpace15,
          if (con.data.value?.agentPhone != null)
            Obx(
              () => con.agentNumber.value == null
                  ? CustomButton(
                      text: 'Get Number',
                      onTap: () => Get.toNamed(
                        AppRoutes.submitUserDetails,
                        arguments: {
                          'lead_type': 'property',
                          'source': 'property_detail',
                          'property_id': con.data.value!.id,
                          'agent_id': con.data.value!.createdBy,
                          'agent_name':
                              con.data.value?.agentName ??
                              con.data.value!.creator.name,
                        },
                      ),
                    )
                  : CustomButton(
                      text: 'Call Now',
                      onTap: () => makePhoneCall(con.agentNumber.value),
                    ),
            ),
        ],
      ),
    );
  }
}
