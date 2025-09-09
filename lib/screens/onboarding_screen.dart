import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      "title": "Welcome to Jal Rakshak",
      "desc": "Together we safeguard our community’s water resources.",
      "image": "assets/images/splash1.png",
    },
    {
      "title": "About Jal Community",
      "desc":
      "The Jal Community unites people for safe water, health, and awareness.",
      "image": "assets/images/splash2.png",
    },
    {
      "title": "Why Jal Community?",
      "desc":
      "Created to spread awareness, report issues, and protect public health.",
      "image": "assets/images/splash3.png",
    },
  ];

  void _skip() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _nextPage() {
    if (_currentPage == _pages.length - 1) {
      _skip();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xff2ca58d);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                return Column(
                  children: [
                    // Top app bar area
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (index > 0)
                            IconButton(
                              icon: const Icon(Icons.arrow_back,
                                  color: Colors.teal),
                              onPressed: _prevPage,
                            )
                          else
                            const SizedBox(width: 48), // keep space aligned
                          TextButton(
                            onPressed: _skip,
                            child: const Text("Skip",
                                style: TextStyle(color: Colors.teal)),
                          ),
                        ],
                      ),
                    ),

                    // Image
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Image.asset(
                          _pages[index]["image"]!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    // Title & Description
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 20),
                      child: Column(
                        children: [
                          Text(
                            _pages[index]["title"]!,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _pages[index]["desc"]!,
                            style: const TextStyle(
                                fontSize: 16, color: Colors.black54),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 30),
                          if (index == _pages.length - 1)
                            ElevatedButton(
                              onPressed: _skip,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 40, vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                "Get Started",
                                style: TextStyle(
                                    fontSize: 18, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Page indicator
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _pages.length,
                              (dotIndex) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            height: 8,
                            width: _currentPage == dotIndex ? 22 : 8,
                            decoration: BoxDecoration(
                              color: _currentPage == dotIndex
                                  ? primaryColor
                                  : primaryColor.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: _currentPage < _pages.length - 1
          ? FloatingActionButton(
        onPressed: _nextPage,
        backgroundColor: primaryColor,
        child: const Icon(Icons.arrow_forward, color: Colors.white),
      )
          : null,
    );
  }
}
