import 'package:flutter/material.dart';
import 'package:image_processing/core/responsive/extentions.dart';
import 'package:image_processing/features/home/view/home.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _floatingText;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _floatingText = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: const Offset(0, 0.5),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Infinite up & down movement
    _controller.repeat(reverse: true);

    Future.delayed(const Duration(seconds: 20), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Home()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// Static background image
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Image.asset(
              'assets/images/img.jpg',
              fit: BoxFit.cover,
              cacheHeight: 2000,
              cacheWidth: 2000,
            ),
          ),

          /// Floating text
          Center(
            child: SlideTransition(
              position: _floatingText,
              child: Text(
                "Image Processing",
                style: TextStyle(
                  fontSize: 50.s,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
