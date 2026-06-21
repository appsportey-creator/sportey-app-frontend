import 'package:flutter/material.dart';
import 'package:sportey/auth.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:google_fonts/google_fonts.dart';


class BadmintonOnboarding extends StatefulWidget {
  const BadmintonOnboarding({super.key});

  @override
  _BadmintonOnboardingState createState() => _BadmintonOnboardingState();
}

class _BadmintonOnboardingState extends State<BadmintonOnboarding> {
  final PageController _controller = PageController();
  bool isLastPage = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(bottom: 80),
        child: PageView(
          controller: _controller,
          onPageChanged: (index) {
            setState(() => isLastPage = index == 2);
          },
          children: [
            buildPage(
              color: Colors.green.shade50,
              url: 'assets/images/badminton_1.png', 
              title: 'Find Local Courts',
              subtitle: 'Discover available badminton courts near you and book your slot instantly.',
            ),
            buildPage(
              color: Colors.blue.shade50,
              url: 'assets/images/badminton_2.png',
              title: 'Meet Your Match',
              subtitle: 'Connect with players of your skill level, from beginners to pro smashers.',
            ),
            buildPage(
              color: Colors.orange.shade50,
              url: 'assets/images/tournaments.png',
              title: 'Join Pick-up Games',
              subtitle: 'Jump into friendly matches or competitive tournaments happening today.',
            ),
          ],
        ),
      ),
      bottomSheet: isLastPage
          ? TextButton(
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                foregroundColor: Colors.white,
                backgroundColor: Colors.green.shade700,
                minimumSize: const Size.fromHeight(80),
              ),
              child: const Text('GET STARTED', style: TextStyle(fontSize: 20)),
              onPressed: () {
                // Navigate to Login/Home
                Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) =>  AuthScreen()),
                    );
              },
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              height: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    child: const Text('SKIP'),
                    onPressed: () => _controller.jumpToPage(2),
                  ),
                  Center(
                    child: SmoothPageIndicator(
                      controller: _controller,
                      count: 3,
                      effect: WormEffect(
                        spacing: 16,
                        dotColor: Colors.black26,
                        activeDotColor: Colors.green.shade700,
                      ),
                      onDotClicked: (index) => _controller.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeIn,
                      ),
                    ),
                  ),
                  TextButton(
                    child: const Text('NEXT'),
                    onPressed: () => _controller.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

Widget buildPage({
  required Color color,
  required String url,
  required String title,
  required String subtitle,
}) {
  return Container(
    color: Colors.white, // Base color
    child: Column(
      children: [
        // Top Section: Image with a stylish background shape
        Expanded(
          flex: 3,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Decorative background circle
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
              // The Actual Image
              Padding(
                padding: const EdgeInsets.all(40.0),
                child: Image.asset(
                  url,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),

        // Bottom Section: Text Content
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(40),
                topRight: Radius.circular(40),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    height: 1.5,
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