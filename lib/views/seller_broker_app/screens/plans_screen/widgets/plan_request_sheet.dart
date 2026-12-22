import 'package:flutter/services.dart';

import '../../../../../utils/app_imports.dart';
import '../plan_models.dart';
import '../seller_plans_controller.dart';

/// Asks how the seller will pay and sends the plan request. Nothing is paid
/// in the app: the team activates the plan once the payment is confirmed.
Future<void> showPlanRequestSheet(SellerPlan plan) async {
  final con = Get.find<SellerPlansController>();
  final reason = con.blockReason(plan);
  if (reason != null) {
    AppToast.error(reason);
    return;
  }
  await Get.bottomSheet(
    _PlanRequestSheet(plan: plan, con: con),
    isScrollControlled: true,
    backgroundColor: white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
  );
}

class _PlanRequestSheet extends StatefulWidget {
  final SellerPlan plan;
  final SellerPlansController con;

  const _PlanRequestSheet({required this.plan, required this.con});

  @override
  State<_PlanRequestSheet> createState() => _PlanRequestSheetState();
}

class _PlanRequestSheetState extends State<_PlanRequestSheet> {
  final _reference = TextEditingController();
  final _note = TextEditingController();

  String _method = planPaymentMethods.first.value;
  bool _isSending = false;
  String _error = '';

  /// The server's answer, once the request is sent.
  Map? _result;

  SellerPlan get _plan => widget.plan;

  PlanPaymentMethod get _selectedMethod =>
      planPaymentMethods.firstWhere((e) => e.value == _method);

  @override
  void dispose() {
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    closeKeyboard();
    setState(() {
      _isSending = true;
      _error = '';
    });
    try {
      final result = await widget.con.requestPlan(
        _plan,
        paymentMethod: _method,
        paymentReference: _selectedMethod.referenceLabel == null
            ? null
            : _reference.text.trim(),
        note: _note.text.trim(),
      );
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSending,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: Get.height * .88),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20 + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 40,
                    decoration: BoxDecoration(
                      color: grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                heightSpace15,
                if (_result != null) _success() else ..._form(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _form() {
    return [
      _planSummary(),
      heightSpace20,
      if (_plan.isFree)
        _infoBox(
          'This plan is free. It will be active right away and you can list '
          'up to ${_plan.totalListings} '
          '${_plan.totalListings == 1 ? 'property' : 'properties'}.',
          color: Colors.green,
          icon: Icons.check_circle_outline_rounded,
        )
      else ...[
        CustomText.kText(
          'How will you pay?',
          size: 16,
          weight: FontWeight.w700,
          color: AppColors.secondary,
        ),
        heightSpace10,
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.3,
          children: [
            for (final method in planPaymentMethods) _methodTile(method),
          ],
        ),
        heightSpace15,
        if (_selectedMethod.referenceLabel case final label?)
          AppTextfield(
            label: '$label (if already paid)',
            hintText: 'Enter $label',
            controller: _reference,
            maxLines: 1,
            inputFormatters: [LengthLimitingTextInputFormatter(255)],
          ),
        AppTextfield(
          label: 'Note (optional)',
          hintText: 'e.g. Will visit the office on Monday',
          controller: _note,
          minLines: 2,
          maxLines: 3,
          inputAction: TextInputAction.newline,
          inputType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(1000)],
        ),
        _infoBox(
          'No online payment is taken here. Our team will contact you, and '
          'your plan becomes active as soon as the payment of '
          '${_plan.priceText} is confirmed.',
          color: Colors.amber,
          icon: Icons.info_outline_rounded,
        ),
      ],
      if (_error.isNotEmpty) ...[
        heightSpace12,
        _infoBox(_error, color: red, icon: Icons.error_outline_rounded),
      ],
      heightSpace20,
      CustomButton(
        text: _plan.isFree ? 'Activate Free Plan' : 'Send Plan Request',
        showLoader: _isSending.obs,
        onTap: _isSending ? null : _send,
      ),
      heightSpace8,
      TextButton(
        onPressed: _isSending ? null : Get.back,
        child: CustomText.kText('Cancel', color: AppColors.subtitle),
      ),
    ];
  }

  Widget _planSummary() {
    return Row(
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.primary,
          ),
        ),
        widthSpace12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText.kText(
                _plan.name,
                size: 18,
                weight: FontWeight.w700,
                family: CustomFonts.outfit,
                color: AppColors.secondary,
              ),
              CustomText.kText(
                '${_plan.listingsText}  •  ${_plan.validityText}',
                size: 12,
                lines: 2,
                color: AppColors.subtitle,
              ),
            ],
          ),
        ),
        widthSpace8,
        CustomText.kText(
          '${_plan.priceText}${_plan.periodSuffix}',
          size: 16,
          weight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _methodTile(PlanPaymentMethod method) {
    final isSelected = method.value == _method;
    return Material(
      color: isSelected ? AppColors.primary.withValues(alpha: .08) : white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? AppColors.primary : grey.shade300,
          width: isSelected ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() {
          _method = method.value;
          _reference.clear();
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(
                method.icon,
                size: 22,
                color: isSelected ? AppColors.primary : AppColors.subtitle,
              ),
              widthSpace8,
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText.kText(
                      method.label,
                      size: 14,
                      weight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                    CustomText.kText(
                      method.hint,
                      size: 11,
                      color: AppColors.subtitle,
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

  Widget _infoBox(
    String message, {
    required MaterialColor color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color.shade800),
          widthSpace8,
          Expanded(
            child: CustomText.kText(
              message,
              size: 13,
              lines: null,
              color: color.shade900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _success() {
    final data = _result!['data'];
    final order = data is Map && data['order'] is Map ? data['order'] : null;
    final orderNo = order?['order_no']?.toString() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heightSpace10,
        Center(
          child: Container(
            height: 84,
            width: 84,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_rounded,
              size: 52,
              color: Colors.green.shade600,
            ),
          ),
        ),
        heightSpace20,
        CustomText.kText(
          _result!['message']?.toString() ??
              (_plan.isFree
                  ? 'Your free plan is active.'
                  : 'Your plan request has been sent.'),
          size: 17,
          lines: null,
          weight: FontWeight.w700,
          align: TextAlign.center,
          color: AppColors.secondary,
        ),
        if (!_plan.isFree && orderNo.isNotEmpty) ...[
          heightSpace12,
          Center(
            child: InkWell(
              onTap: () =>
                  copyToClipboard(orderNo, message: 'Order number copied.'),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText.kText(
                      'Order No: $orderNo',
                      size: 14,
                      weight: FontWeight.w600,
                    ),
                    widthSpace8,
                    Icon(Icons.copy_rounded, size: 16, color: grey.shade600),
                  ],
                ),
              ),
            ),
          ),
          heightSpace8,
          CustomText.kText(
            'Keep it for your payment. Our team will contact you soon.',
            size: 13,
            lines: null,
            align: TextAlign.center,
            color: AppColors.subtitle,
          ),
        ],
        heightSpace25,
        CustomButton(text: 'Done', onTap: Get.back),
      ],
    );
  }
}
