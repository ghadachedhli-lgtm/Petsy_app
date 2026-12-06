import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../auth/login_screen.dart';
import 'onboarding_hero.dart';

class _PageData {
  final String title;
  final String subtitle;
  final String image;
  final double imageTop;
  final double imageHeight;
  final bool fadeBottom;
  const _PageData(this.title, this.subtitle, this.image, this.imageTop, this.imageHeight,
      {this.fadeBottom = false});
}

// Export "image 1" and "image 2" from Figma into assets/images/ with these names.
const _pages = [
  _PageData(
    'Smart\nPet Care',
    'All your pet’s needs, made smarter and easier.',
    'assets/images/onboarding_dog.png',
    137,
    275,
    fadeBottom: true,
  ),
  _PageData(
    'Everything\nyour pet needs',
    'Find a vet, book grooming, adopt a friend or meet a trusted pet sitter.',
    'assets/images/onboarding_cat.png',
    175,
    176,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  void _goTo(int i) => _controller.animateToPage(
        i,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );

  void _next() {
    if (_isLast) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else {
      _goTo(_index + 1);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => _OnboardingPage(data: _pages[i], index: i),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 16),
              child: Row(
                children: [
                  Material(
                    color: const Color(0xFFF0F0F4),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _index == 0 ? null : () => _goTo(_index - 1),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: Icon(
                          Icons.arrow_back,
                          size: 20,
                          color: _index == 0 ? AppColors.line : AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: FilledButton(
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.ink,
                          shape: const StadiumBorder(),
                          textStyle:
                              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_isLast ? 'Next' : 'Let’s Go'),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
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

class _OnboardingPage extends StatelessWidget {
  final _PageData data;
  final int index;
  const _OnboardingPage({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OnboardingHero(
          imageAsset: data.image,
          imageTop: data.imageTop,
          imageHeight: data.imageHeight,
          fadeBottom: data.fadeBottom,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 14, 32, 0),
          child: Row(
            children: List.generate(_pages.length, (i) {
              final active = i == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(right: 6),
                width: active ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? AppColors.ink : AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 18, 32, 0),
          child: Text(
            data.title,
            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, height: 1.1),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 12, 32, 0),
          child: Text(
            data.subtitle,
            style: const TextStyle(fontSize: 14, color: AppColors.inkSecondary, height: 1.5),
          ),
        ),
      ],
    ),
    );
  }
}
