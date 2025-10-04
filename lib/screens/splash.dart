import 'dart:async';
import 'package:flutter/material.dart';
import 'package:logger/web.dart';
import 'package:nextstep/api/user_db/user_controller.dart';
import 'package:nextstep/provider/ip_address_provider.dart';
import 'package:nextstep/ui/entry_point.dart';
import 'package:provider/provider.dart';
import 'intro_slider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const routeName = '/splash';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _logoController;
  late final Animation<double> _scale;
  int _bgPhase = 0;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.92, end: 1.08).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeInOut));

    Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _bgPhase = 1);
    });

    // Initialize and wait for user state
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final logger = Logger();
      
      try {
        // Start network initialization and user loading in parallel
        await Future.wait([
          _initializeNetwork(),
          Future.delayed(const Duration(milliseconds: 1100)), // Minimum splash time
        ]);
        
        if (!mounted) return;
        
        // Get the user controller and wait for initialization
        final userController = Provider.of<UserController>(context, listen: false);
        await userController.initializeCurrentUser();
        
        if (!mounted) return;
        
        final currentUser = userController.currentUser;
        logger.i('User state loaded: ${currentUser != null ? 'User found' : 'No user logged in'}');
        
        // Navigate based on auth state
        if (mounted) {
          if (currentUser != null) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const EntryPoint()),
            );
          } else {
            Navigator.of(context).pushReplacementNamed(IntroSlider.routeName);
          }
        }
      } catch (e) {
        logger.e('Error during initialization: $e');
        // Fallback to intro slider on error
        if (mounted) {
          // ignore: use_build_context_synchronously
          Navigator.of(context).pushReplacementNamed(IntroSlider.routeName);
        }
      }
    });
  }
  Future<void> _initializeNetwork() async {
    final networkProvider = Provider.of<NetworkProvider>(context, listen: false);
    await networkProvider.initialize();
    
  
  }
  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  LinearGradient get _gradient => _bgPhase == 0
      ? const LinearGradient(
          colors: [Color(0xFF6A5AE0), Color(0xFF8E8FFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      : const LinearGradient(
          colors: [Color(0xFF5E60CE), Color(0xFF64DFDF)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        );

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(gradient: _gradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scale,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24, width: 2),
                  ),
                  child: const Icon(Icons.school_rounded, size: 64, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'NextStep',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              const CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
} 