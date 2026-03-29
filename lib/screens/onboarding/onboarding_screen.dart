import 'package:flutter/material.dart';
import '../../theme/karma_colors.dart';

class OnboardingPage {
  final String title;
  final String subtitle;
  final Color accentColor;

  const OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });
}

const _pages = [
  OnboardingPage(
    title: 'Give something good',
    subtitle: 'Share the things you no longer need\nand brighten someone\'s day.',
    accentColor: KarmaColors.amber,
  ),
  OnboardingPage(
    title: 'Get something good',
    subtitle:
        'Discover treasures from your community\nthat are waiting for a new home.',
    accentColor: KarmaColors.teal,
  ),
  OnboardingPage(
    title: 'Join the Karma flow',
    subtitle:
        'Connect with generous people nearby\nand start trading today.',
    accentColor: KarmaColors.amber,
  ),
];

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinish;
  const OnboardingScreen({super.key, required this.onFinish});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _currentPage < _pages.length - 1
                    ? TextButton(
                        onPressed: widget.onFinish,
                        child: Text('Skip',
                            style: TextStyle(color: KarmaColors.charcoalLight)),
                      )
                    : const SizedBox(height: 48),
              ),
            ),
            // Pager
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) =>
                    _OnboardingPageContent(page: _pages[index]),
              ),
            ),
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 10 : 8,
                  height: _currentPage == index ? 10 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index
                        ? _pages[_currentPage].accentColor
                        : KarmaColors.charcoalLight.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Bottom button
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 32).copyWith(bottom: 48),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _currentPage == _pages.length - 1
                      ? widget.onFinish
                      : () => _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _pages[_currentPage].accentColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageContent extends StatelessWidget {
  final OnboardingPage page;
  const _OnboardingPageContent({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.accentColor.withValues(alpha: 0.15),
            ),
            child: Center(
              child: Text(
                page.title[0].toUpperCase(),
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: page.accentColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 48),
          Text(
            page.title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: KarmaColors.charcoal,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            page.subtitle,
            style: TextStyle(fontSize: 16, color: KarmaColors.charcoalLight),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
