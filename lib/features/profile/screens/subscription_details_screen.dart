import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/subscription_service.dart';

class SubscriptionDetailsScreen extends StatelessWidget {
  final String planName;
  final String price;

  const SubscriptionDetailsScreen({
    super.key,
    this.planName = 'Premium',
    this.price = '\$14.99',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<SubscriptionDetails>(
          stream: SubscriptionService.instance.watchSubscription(),
          builder: (context, subSnap) {
            final sub = subSnap.data;
            final activePlan =
                (sub != null && sub.isActive) ? sub.planName : planName;
            final activePrice =
                (sub != null && sub.isActive) ? sub.price : price;
            final startDate = (sub != null && sub.isActive)
                ? sub.startDateFormatted
                : '16 Feb, 2025';
            final endDate = (sub != null && sub.isActive)
                ? sub.endDateFormatted
                : '15 Feb, 2026';
            final paymentMethod =
                (sub != null && sub.isActive) ? sub.paymentMethod : 'Card';

            return StreamBuilder<List<InvoiceRecord>>(
              stream: SubscriptionService.instance.watchInvoices(),
              builder: (context, invSnap) {
                final remoteInvoices = invSnap.data ?? const <InvoiceRecord>[];
                final invoices = remoteInvoices.isNotEmpty
                    ? remoteInvoices
                    : [
                        InvoiceRecord(
                          id: 'fallback_1',
                          date: startDate,
                          amount: '-$activePrice',
                          planName: activePlan,
                        ),
                      ];

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context, true),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: Color(0xFF1C1C1E),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.chevron_left,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Subscription',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Merriweather Sans',
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Manage your subscription details',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 9.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Active Badge Pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E2538),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 3.5,
                              backgroundColor: AppColors.primaryBlue,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Subscription Active',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 26),

                      // Subscription Details
                      const Text(
                        'Subscription Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Merriweather Sans',
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildDetailRow('Plan', activePlan),
                      _buildDetailRow('Start Date', startDate),
                      _buildDetailRow('End Date', endDate),
                      _buildDetailRow('Payment Method', paymentMethod),
                      _buildDetailRow('Price', activePrice),

                      const SizedBox(height: 26),

                      // Cancel Subscription CTA
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            try {
                              await SubscriptionService.instance
                                  .cancelSubscription();
                            } catch (_) {}
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Subscription cancelled'),
                              ),
                            );
                            Navigator.pop(context, false);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: const Text(
                            'Cancel Subscription',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Invoice Section
                      const Text(
                        'Invoice',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Merriweather Sans',
                        ),
                      ),
                      const SizedBox(height: 14),

                      ...invoices.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.date,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                ),
                              ),
                              Text(
                                item.amount,
                                style: const TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
