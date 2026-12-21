import 'package:bhumi_manthan/views/seller_broker_app/screens/dashboard_screen/seller_dashboard_screen_controller.dart';

import '../../../../utils/app_imports.dart';
import '../../models/dashboard_model.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final controller = Get.put(SellerDashboardController());

  final sc = ScrollController();

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),
      appBar: CustomAppbar(
        title: 'Dashboard',
        showLeading: false,
        scrollController: sc,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.dashboard.value == null) {
          return AppLoader.widget();
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.dashboard.value == null) {
          return ApiErrorWidget(
            message: controller.errorMessage.value,
            onRetry: controller.getDashboard,
          );
        }

        final data = controller.dashboard.value;

        if (data == null) {
          return ApiErrorWidget(
            message: controller.errorMessage.value,
            onRetry: controller.getDashboard,
          );
        }

        return AppRefreshIndicator(
          onRefresh: controller.getDashboard,
          child: Stack(
            children: [
              ListView(
                controller: sc,
                padding: EdgeInsets.all(AppDimentions.defaultScreenPadding),
                children: [
                  // Header
                  Text(
                    'Here is what is happening with your business.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Stats
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.15,
                    children: [
                      _StatCard(
                        title: 'Total Properties',
                        value: data.stats.totalProperties.total,
                        thisMonth: data.stats.totalProperties.thisMonth,
                        change: data.stats.totalProperties.change,
                        icon: Icons.apartment,
                        color: const Color(0xff4F46E5),
                      ),
                      _StatCard(
                        title: 'Active Listings',
                        value: data.stats.activeListings.total,
                        thisMonth: data.stats.activeListings.thisMonth,
                        change: data.stats.activeListings.change,
                        icon: Icons.home_work_outlined,
                        color: const Color(0xff0D9488),
                      ),
                      _StatCard(
                        title: 'Total Enquiries',
                        value: data.stats.totalEnquiries.total,
                        thisMonth: data.stats.totalEnquiries.thisMonth,
                        change: data.stats.totalEnquiries.change,
                        icon: Icons.question_answer_outlined,
                        color: const Color(0xffEA8A16),
                      ),
                      _StatCard(
                        title: 'Total Events',
                        value: data.stats.totalEvents.total,
                        thisMonth: data.stats.totalEvents.thisMonth,
                        change: data.stats.totalEvents.change,
                        icon: Icons.event_available_outlined,
                        color: const Color(0xffDB2777),
                        subtitle: '${data.stats.totalEvents.upcoming} upcoming',
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Monthly chart
                  _SectionHeader(
                    title: 'Monthly Activity',
                    subtitle: 'Properties and enquiries',
                  ),
                  const SizedBox(height: 12),
                  _MonthlyChart(data: data.monthly),

                  const SizedBox(height: 24),

                  // Property types
                  _SectionHeader(
                    title: 'Property Types',
                    subtitle: 'Your listed property categories',
                  ),
                  const SizedBox(height: 12),
                  _PropertyTypesCard(types: data.propertyTypes),

                  const SizedBox(height: 24),

                  // Recent properties
                  _SectionHeader(
                    title: 'Recent Properties',
                    subtitle: 'Your latest property listings',
                    actionText: 'View All',
                  ),
                  const SizedBox(height: 12),

                  if (data.recentProperties.isEmpty)
                    const _EmptySection(message: 'No properties found.')
                  else
                    ...data.recentProperties.map(
                      (property) =>
                          _RecentPropertyCard(property: property, onTap: () {}),
                    ),

                  const SizedBox(height: 24),

                  // Recent enquiries
                  _SectionHeader(
                    title: 'Recent Enquiries',
                    subtitle: '${data.enquiryUnread} unread enquiries',
                    actionText: 'View All',
                  ),
                  const SizedBox(height: 12),

                  if (data.recentEnquiries.isEmpty)
                    const _EmptySection(message: 'No recent enquiries.')
                  else
                    ...data.recentEnquiries.map(
                      (enquiry) => AppContainer(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: AppColors.primary.withValues(
                                    alpha: 0.10,
                                  ),
                                  child: Text(
                                    enquiry.name.isNotEmpty
                                        ? enquiry.name[0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        enquiry.name.isNotEmpty
                                            ? enquiry.name
                                            : 'Unknown Customer',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        enquiry.propertyTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (!enquiry.isRead)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withValues(
                                        alpha: 0.10,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'NEW',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            const SizedBox(height: 14),
                            Divider(height: 1, color: Colors.grey.shade200),
                            const SizedBox(height: 12),

                            // Email
                            Row(
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    enquiry.email.isNotEmpty
                                        ? enquiry.email
                                        : 'No email provided',
                                    style: const TextStyle(fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 9),

                            // Phone and date
                            Row(
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    enquiry.phone.isNotEmpty
                                        ? enquiry.phone
                                        : 'No phone provided',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                if (enquiry.createdAt != null)
                                  Text(
                                    formatDateDMY(enquiry.createdAt!),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 30),
                ],
              ),

              if (controller.isLoading.value)
                const LinearProgressIndicator(minHeight: 2),
            ],
          ),
        );
      }),
      floatingActionButton: SizedBox(
        height: 45,
        child: FloatingActionButton.extended(
          onPressed: () {},
          backgroundColor: AppColors.primary,
          icon: Icon(Icons.add, color: white),
          label: CustomText.kText('Add Property', color: white, size: 16),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// Stat card
// --------------------------------------------------

class _StatCard extends StatelessWidget {
  final String title;
  final int value;
  final int thisMonth;
  final double change;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const _StatCard({
    required this.title,
    required this.value,
    required this.thisMonth,
    required this.change,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = change >= 0;

    return AppContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Icon(
                isPositive ? Icons.trending_up : Icons.trending_down,
                size: 17,
                color: isPositive ? Colors.green : Colors.red,
              ),
            ],
          ),
          const Spacer(),
          Text(
            '$value',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle ??
                '$thisMonth this month  •  ${change > 0 ? '+' : ''}${change.toStringAsFixed(0)}%',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: isPositive ? Colors.green.shade700 : Colors.red.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// Monthly chart
// --------------------------------------------------

class _MonthlyChart extends StatefulWidget {
  final List<MonthlyStat> data;

  const _MonthlyChart({required this.data});

  @override
  State<_MonthlyChart> createState() => _MonthlyChartState();
}

class _MonthlyChartState extends State<_MonthlyChart> {
  final ScrollController _chartController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chartController.hasClients) {
        _chartController.jumpTo(_chartController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _chartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxValue = widget.data.fold<int>(
      0,
      (previous, item) => [
        previous,
        item.properties,
        item.enquiries,
      ].reduce((a, b) => a > b ? a : b),
    );

    return AppContainer(
      child: Column(
        children: [
          Row(
            children: [
              _Legend(color: const Color(0xff4F46E5), label: 'Properties'),
              const SizedBox(width: 20),
              _Legend(color: const Color(0xff0D9488), label: 'Enquiries'),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 150,
            child: widget.data.isEmpty
                ? const Center(child: Text('No monthly data available'))
                : ListView.separated(
                    controller: _chartController,
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.data.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final item = widget.data[index];

                      return SizedBox(
                        width: 38,
                        child: Column(
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _Bar(
                                    value: item.properties,
                                    maxValue: maxValue,
                                    color: const Color(0xff4F46E5),
                                  ),
                                  const SizedBox(width: 3),
                                  _Bar(
                                    value: item.enquiries,
                                    maxValue: maxValue,
                                    color: const Color(0xff0D9488),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.month,
                              style: const TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final int value;
  final int maxValue;
  final Color color;

  const _Bar({
    required this.value,
    required this.maxValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final height = maxValue == 0
        ? 2.0
        : (value / maxValue * 115).clamp(2.0, 115.0);

    return Container(
      width: 10,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 4, backgroundColor: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

// --------------------------------------------------
// Property types
// --------------------------------------------------

class _PropertyTypesCard extends StatelessWidget {
  final List<PropertyTypeStat> types;

  const _PropertyTypesCard({required this.types});

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      child: types.isEmpty
          ? const Text('No property type data available.')
          : Column(
              children: types.map((item) {
                final percentage = item.percentage.clamp(0.0, 100.0);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${item.count} (${percentage.toStringAsFixed(0)}%)',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade200,
                          color: const Color(0xff4F46E5),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}

// --------------------------------------------------
// Recent property card
// --------------------------------------------------

class _RecentPropertyCard extends StatelessWidget {
  final RecentProperty property;
  final VoidCallback onTap;

  const _RecentPropertyCard({required this.property, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: property.mainImage.isEmpty
                    ? Container(
                        width: 90,
                        height: 90,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.home_outlined),
                      )
                    : Image.network(
                        property.mainImage,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 90,
                          height: 90,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${property.propertyType} • ${property.listingType}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '₹${_formatPrice(property.price)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff4F46E5),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${property.location}, ${property.city}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        _StatusChip(isActive: property.isActive),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatPrice(String value) {
  final price = double.tryParse(value);
  if (price == null) return value;

  return price.toStringAsFixed(price == price.roundToDouble() ? 0 : 2);
}

class _StatusChip extends StatelessWidget {
  final bool isActive;

  const _StatusChip({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final color = isActive ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// --------------------------------------------------
// Common widgets
// --------------------------------------------------

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        if (actionText != null)
          TextButton(onPressed: onAction, child: Text(actionText!)),
      ],
    );
  }
}

class _EmptySection extends StatelessWidget {
  final String message;

  const _EmptySection({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _cardDecoration(),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey.shade600),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 45),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.grey.shade100),
  );
}
