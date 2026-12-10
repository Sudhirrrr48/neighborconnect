import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Terms & Community Rules'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.primary.withOpacity(0.2),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 15,
                        color: AppTheme.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Community Charter',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'NeighborConnect Guidelines & Terms',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'By posting or responding to requests on NeighborConnect, you agree to uphold these standards to keep our neighborhood safe, respectful, and reliable.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Rule Cards
          _ruleCard(
            number: '01',
            title: 'Respect & Good Faith',
            icon: Icons.handshake_outlined,
            points: [
              'Treat all neighbors with courtesy, honesty, and respect.',
              'Only submit help offers when you genuinely intend and have the ability to follow through.',
              'Communicate promptly if your availability or plans change.',
            ],
          ),

          const SizedBox(height: 12),

          _ruleCard(
            number: '02',
            title: 'Privacy & Data Protection',
            icon: Icons.lock_outline_rounded,
            points: [
              'Exact physical locations and contact numbers are hidden until a requester explicitly accepts a help offer.',
              'Do not share, screenshot, or distribute another neighbor\'s phone number, email, or address outside your coordination.',
            ],
          ),

          const SizedBox(height: 12),

          _ruleCard(
            number: '03',
            title: 'Personal Safety First',
            icon: Icons.shield_outlined,
            points: [
              'For in-person assistance, meet in well-lit, common, or public areas whenever practical.',
              'Never share sensitive financial credentials, passwords, or private identification documents.',
              'If a request feels unsafe or inappropriate, do not engage and report it immediately.',
            ],
          ),

          const SizedBox(height: 12),

          _ruleCard(
            number: '04',
            title: 'Accurate & Appropriate Requests',
            icon: Icons.fact_check_outlined,
            points: [
              'Select the accurate category and clearly specify whether the task is remote or in-person.',
              'Commercial spam, misleading listings, unlawful requests, or harassment are strictly prohibited.',
              'Mark your request as "Help Acquired" once resolved so neighbors know it is complete.',
            ],
          ),

          const SizedBox(height: 12),

          _ruleCard(
            number: '05',
            title: 'Platform Responsibility',
            icon: Icons.gavel_outlined,
            points: [
              'NeighborConnect facilitates community introductions and does not directly employ or supervise helpers.',
              'Users are responsible for exercising reasonable judgment when arranging in-person assistance.',
            ],
          ),
        ],
      ),
    );
  }

  Widget _ruleCard({
    required String number,
    required String title,
    required IconData icon,
    required List<String> points,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: AppTheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                number,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppTheme.border),
          const SizedBox(height: 12),
          ...points.map(
                (point) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      point,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textSecondary,
                        height: 1.45,
                      ),
                    ),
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