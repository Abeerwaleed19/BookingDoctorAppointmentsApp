import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../wedgits/button_wedgit.dart';
import 'signin.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int currentIndex = 0;

  final List<Map<String, String>> pages = [
    {
      "image": "assets/images/onboarding1.jpg",
      "title": "Meet Doctors Online",
      "desc":  "Connect with Specialized Doctors Online for Convenient and Comprehensive Medical Consultations.",
    },
    {
      "image": "assets/images/onboarding2.png",
      "title": "Connect with Specialists",
      "desc":  "Find the Right Specialist for Your Needs and Get Access to Expert Medical Care Anytime"

    },
    {
      "image": "assets/images/onboarding3.jpg",
      "title": "Thousands of Online Specialists",
      "desc": "Explore a Vast Array of Online Medical Specialists, Offering an Extensive Range of Expertise Tailored to Your Healthcare Needs.",
    },
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingSeen', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const SignIn()),
    );
  }

  void next() {
    if (currentIndex == pages.length - 1) {
      finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: pages.length,
              onPageChanged: (index) {
                setState(() {
                  currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return Image.asset(
                  pages[index]["image"]!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              child: Column(
                spacing: 12,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    pages[currentIndex]["title"]!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    pages[currentIndex]["desc"]!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Color(0xFF9AA0A6)),
                  ),
                  SizedBox(height: 4),
                  ButtonWidget(
                    btnText: currentIndex == pages.length - 1
                        ? "Get Started"
                        : "Next",
                    onPressed: next,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(pages.length, (index) {
                      final active = index == currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? Color(0xFF1F2A3C) : Color(0xFFE8EAED),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  GestureDetector(
                    onTap: finish,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 16,
                      ),
                      child: Text(
                        "Skip",
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF9AA0A6),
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
