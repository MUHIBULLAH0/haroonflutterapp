import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/subscription_service.dart';
import 'subscription_details_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String planName;
  final String priceText;

  const PaymentScreen({
    super.key,
    this.planName = 'Premium',
    this.priceText = '\$14.99',
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  bool _isValidPayment() {
    final name = _nameController.text.trim();
    final digits = _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
    final expiry = _expiryController.text.trim();
    final cvv = _cvvController.text.replaceAll(RegExp(r'\D'), '');

    if (name.isEmpty || digits.length < 12 || expiry.isEmpty || cvv.length < 3) {
      return false;
    }
    if (digits.endsWith('0000')) {
      return false;
    }
    return true;
  }

  Future<void> _onContinue() async {
    if (_isValidPayment()) {
      final digits = _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
      try {
        await SubscriptionService.instance.activateSubscription(
          planName: widget.planName,
          priceText: widget.priceText,
          cardDigits: digits,
        );
      } catch (_) {}
      if (!mounted) return;
      _showPaymentResultDialog(success: true);
    } else {
      _showPaymentResultDialog(success: false);
    }
  }

  Future<void> _showPaymentResultDialog({required bool success}) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (dialogContext) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.82,
              padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Scalloped Seal Badge (Blue checkmark or Red cross)
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: CustomPaint(
                      painter: _ScallopedBadgePainter(
                        color: success
                            ? AppColors.primaryBlue
                            : const Color(0xFFFF1E1E),
                      ),
                      child: Center(
                        child: Icon(
                          success ? Icons.check_rounded : Icons.close_rounded,
                          color: Colors.black,
                          size: 38,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    success ? 'Payment Successful!' : 'Payment Failed!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    success
                        ? 'Enjoy your exclusive features — the pro experience starts now!'
                        : "Payment couldn't be processed. Please check your card or try a different method.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                      height: 1.45,
                    ),
                  ),

                  const SizedBox(height: 26),

                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        if (success) {
                          _openSubscriptionDetails();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: Text(
                        success ? 'Get Started' : 'Try Again',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSubscriptionDetails() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => SubscriptionDetailsScreen(
          planName: widget.planName == 'Monthly' ? 'Premium' : widget.planName,
          price: widget.priceText,
        ),
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, result ?? true);
  }

  @override
  Widget build(BuildContext context) {
    final numericPrice = widget.priceText.replaceAll('\$', '');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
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
                  const Text(
                    'Payment',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Merriweather Sans',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              // Card Holder Name
              _buildInputPill(
                controller: _nameController,
                hint: 'Card Holder Name',
              ),

              const SizedBox(height: 14),

              // Card Number
              _buildInputPill(
                controller: _cardNumberController,
                hint: 'Card Number',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 14),

              // Expiry Date + CVV Row
              Row(
                children: [
                  Expanded(
                    child: _buildInputPill(
                      controller: _expiryController,
                      hint: 'Expiry Date',
                      keyboardType: TextInputType.datetime,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInputPill(
                      controller: _cvvController,
                      hint: 'CVV',
                      keyboardType: TextInputType.number,
                      obscureText: true,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Price Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Price:',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.5,
                    ),
                  ),
                  Text(
                    numericPrice,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Merriweather Sans',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputPill({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: const Color(0xFF171719),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.white70,
            fontSize: 11.5,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _ScallopedBadgePainter extends CustomPainter {
  final Color color;

  const _ScallopedBadgePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.49;
    final innerRadius = size.width * 0.37;
    const points = 8;

    final path = Path();
    for (int i = 0; i < points; i++) {
      final angle1 = (i * 2 * math.pi) / points;
      final angleMid = ((i + 0.5) * 2 * math.pi) / points;
      final angle2 = ((i + 1) * 2 * math.pi) / points;

      final pStart = Offset(
        center.dx + innerRadius * math.cos(angle1),
        center.dy + innerRadius * math.sin(angle1),
      );
      final pPeak = Offset(
        center.dx + outerRadius * math.cos(angleMid),
        center.dy + outerRadius * math.sin(angleMid),
      );
      final pEnd = Offset(
        center.dx + innerRadius * math.cos(angle2),
        center.dy + innerRadius * math.sin(angle2),
      );

      if (i == 0) {
        path.moveTo(pStart.dx, pStart.dy);
      }
      path.quadraticBezierTo(pPeak.dx, pPeak.dy, pEnd.dx, pEnd.dy);
    }
    path.close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ScallopedBadgePainter oldDelegate) =>
      oldDelegate.color != color;
}
