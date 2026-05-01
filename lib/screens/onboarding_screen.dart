import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class BazarOnboardingScreen extends StatefulWidget {
  const BazarOnboardingScreen({super.key});

  @override
  State<BazarOnboardingScreen> createState() => _BazarOnboardingScreenState();
}

class _BazarOnboardingScreenState extends State<BazarOnboardingScreen> {

  final PageController _controller = PageController();
  int currentPage = 0;

  final List<Map<String, String>> onboardingData = [
    {
      "image": "images/image1-removebg-preview.png",
      "title": "Now reading books\nwill be easier",
      "desc":  "Discover new worlds, join a vibrant reading community. Start your reading adventure effortlessly with us.",
    },
    {
      "image": "images/image2-removebg-preview.png",
      "title": "Your Bookish Soulmate Awaits",
      "desc":  "Let us be your guide to the perfect read. Discover books tailored to your tastes for a truly rewarding experience.",
    },
    {
      "image": "images/image3-removebg-preview.png",
      "title": "Start Your Adventure",
      "desc":  "Ready to embark on a quest for inspiration an knowledge? Your adventure begins now. Let's go!",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 50),

              GestureDetector(
                onTap: () {
                  _controller.animateToPage(
                    onboardingData.length - 1,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                  );
                },
                child: Text(
                  "Skip",
                  style: GoogleFonts.montserrat(
                    color: Colors.deepPurple,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
              ),

              const SizedBox(height: 35),

              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: onboardingData.length,
                  onPageChanged: (index) {
                    setState(() {
                      currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {

                    final data = onboardingData[index];

                    return Column(
                      children: [

                        Image.asset(
                          data["image"]!,
                          width: 350,
                          height: 350,
                          fit: BoxFit.cover,
                        ),

                        const SizedBox(height: 40),

                        Text(
                          data["title"]!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          data["desc"]!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            color: Colors.grey,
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
                  onboardingData.length,
                      (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: currentPage == index ? 10 : 6,
                    height: currentPage == index ? 10 : 6,
                    decoration: BoxDecoration(
                      color: currentPage == index
                          ? Colors.deepPurple
                          : Colors.grey.shade300,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),


              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {

                    if (currentPage == onboardingData.length - 1) {
                      Navigator.pushNamed(context, "bazar_sign_in_screen");
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Text(
                    currentPage == onboardingData.length - 1
                        ? "Start"
                        : "Next",
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Center(
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    "Sign in",
                    style: GoogleFonts.montserrat(
                      color: Colors.deepPurple,
                      fontSize: 16,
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
}