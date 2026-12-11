import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _index = 0;

  static const _slides = [
    (
      icon: Icons.directions_bus_rounded,
      color: AppColors.primaryLight,
      title: 'Track Every Bus Live',
      subtitle: 'Watch active buses move smoothly in real time with live stop-by-stop timelines.',
    ),
    (
      icon: Icons.notifications_active_rounded,
      color: AppColors.secondaryLight,
      title: 'Smart Arrival & Delay Alerts',
      subtitle: 'Subscribe to your stop and get notified minutes before your bus arrives.',
    ),
    (
      icon: Icons.route_rounded,
      color: AppColors.busAmber,
      title: 'Built for Riders, Drivers & Fleet Admins',
      subtitle: 'One unified platform for passenger commutes, live driver GPS, and fleet dispatch.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    ref.read(onboardingSeenProvider.notifier).setSeen(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _finishOnboarding,
                      child: const Text('Skip'),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (context, i) {
                        final slide = _slides[i];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (i == 0)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.asset(
                                  'assets/images/transit_hero.jpg',
                                  height: 170,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Icon(
                                    slide.icon,
                                    size: 56,
                                    color: slide.color,
                                  ),
                                ),
                              )
                            else if (i == 1)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.asset(
                                  'assets/images/bus_3d_card.jpg',
                                  height: 150,
                                  width: 150,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Icon(
                                    slide.icon,
                                    size: 56,
                                    color: slide.color,
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: 112,
                                height: 112,
                                decoration: BoxDecoration(
                                  color: slide.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                child: Icon(
                                  slide.icon,
                                  size: 56,
                                  color: slide.color,
                                ),
                              ),
                            const SizedBox(height: 28),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              slide.subtitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _index == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _index == i
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () {
                      if (_index < _slides.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                        );
                      } else {
                        _finishOnboarding();
                      }
                    },
                    child: Text(
                      _index < _slides.length - 1 ? 'Next' : 'Get Started',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
