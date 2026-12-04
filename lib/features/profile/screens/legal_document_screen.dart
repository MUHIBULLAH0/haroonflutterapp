import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class LegalSection {
  final String heading;
  final String? body;
  final List<String> bullets;

  const LegalSection({
    required this.heading,
    this.body,
    this.bullets = const [],
  });
}

class LegalDocumentScreen extends StatelessWidget {
  final String title;
  final String lastUpdated;
  final String intro;
  final List<LegalSection> sections;

  const LegalDocumentScreen({
    super.key,
    required this.title,
    required this.lastUpdated,
    required this.intro,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Merriweather Sans',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Scrollable Document Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Last Updated: $lastUpdated',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        intro,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...sections.map(_buildSection),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(LegalSection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.heading,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFamily: 'Merriweather Sans',
            ),
          ),
          if (section.body != null) ...[
            const SizedBox(height: 10),
            Text(
              section.body!,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ],
          if (section.bullets.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...section.bullets.map(
              (bullet) => Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '•  ',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Expanded(
                      child: Text(
                        bullet,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentScreen(
      title: 'Privacy Policy',
      lastUpdated: '12 Feb, 2025',
      intro:
          'Welcome to PureMove Fitness App! Your privacy is important to us. '
          'This Privacy Policy explains how we collect, use, and protect your '
          'information when you use our services.',
      sections: [
        LegalSection(
          heading: '1. Information We Collect',
          body: 'We may collect the following types of information:',
          bullets: [
            'Personal Information: Name, email address, phone number, etc.',
            'Usage Data: Information about how you interact with our app/website.',
            'Device Information: IP address, browser type, and operating system.',
          ],
        ),
        LegalSection(
          heading: '2. How We Use Your Information',
          body: 'We use your information to:',
          bullets: [
            'Improve our services and user experience.',
            'Provide customer support.',
            'Send updates, notifications, or promotional offers.',
            'Ensure security and prevent fraud.',
          ],
        ),
        LegalSection(
          heading: '3. Sharing Your Information',
          body:
              'We do not sell your personal data. However, we may share '
              'information with:',
          bullets: [
            'Service providers assisting in app operations.',
            'Legal authorities if required by law.',
          ],
        ),
      ],
    );
  }
}

class TermsConditionScreen extends StatelessWidget {
  const TermsConditionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentScreen(
      title: 'Terms & Condition',
      lastUpdated: '12 Feb, 2025',
      intro:
          'Welcome to PureMove Fitness App! By using our services, you agree to '
          'the following terms and conditions. Please read them carefully.',
      sections: [
        LegalSection(
          heading: '1. Acceptance of Terms',
          body:
              'By accessing or using our app/website, you agree to be bound by '
              'these terms. If you do not agree, please do not use our services.',
        ),
        LegalSection(
          heading: '2. Use of Services',
          bullets: [
            'You are responsible for maintaining the security of your account.',
            'You must provide accurate and up-to-date information.',
            'We reserve the right to suspend or terminate accounts that violate our policies.',
          ],
        ),
        LegalSection(
          heading: '3. User Accounts',
          bullets: [
            'You are responsible for maintaining the security of your account.',
            'You must provide accurate and up-to-date information.',
            'We reserve the right to suspend or terminate accounts that violate our policies.',
          ],
        ),
        LegalSection(
          heading: '4. Intellectual Property',
          bullets: [
            'All content on PureMove Fitness App (text, images, logos, etc.) is owned by us or licensed to us.',
            'You may not copy, distribute, or modify any content without permission.',
          ],
        ),
      ],
    );
  }
}
