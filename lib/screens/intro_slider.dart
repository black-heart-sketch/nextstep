import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

import 'package:nextstep/ui/entry_point.dart';

class IntroSlider extends StatefulWidget {
  const IntroSlider({super.key});

  static const routeName = '/intro';

  @override
  State<IntroSlider> createState() => _IntroSliderState();
}

class _IntroSliderState extends State<IntroSlider>
    with TickerProviderStateMixin {
  final PageController _controller = PageController();
  int _index = 0;
  
  late AnimationController _floatingController;
  late AnimationController _particleController;
  late AnimationController _pulseController;
  late AnimationController _slideController;
  
  late Animation<double> _floatingAnimation;
  late Animation<double> _particleAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _slideAnimation;

  final List<Map<String, dynamic>> _slides = [
    {
      'title': 'Welcome to the Future',
      'desc': 'AI-powered career & university recommendations that adapt to your unique potential.',
      'icon': Icons.rocket_launch_rounded,
      'color': const Color(0xFF6A5AE0),
      'gradient': [const Color(0xFF6A5AE0), const Color(0xFF9C88FF)],
      'particles': 25,
    },
    {
      'title': 'Smart Recommendations',
      'desc': 'Our AI analyzes your strengths and matches you with perfect programs.',
      'icon': Icons.auto_awesome_rounded,
      'color': const Color(0xFF00BCD4),
      'gradient': [const Color(0xFF00BCD4), const Color(0xFF64DFDF)],
      'particles': 20,
    },
    {
      'title': 'Find Your Place',
      'desc': 'Discover universities where you\'ll thrive and build your dream future.',
      'icon': Icons.explore_rounded,
      'color': const Color(0xFFFF6B6B),
      'gradient': [const Color(0xFFFF6B6B), const Color(0xFFFFE66D)],
      'particles': 30,
    },
  ];

  @override
  void initState() {
    super.initState();
    
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _floatingAnimation = Tween<double>(
      begin: -10,
      end: 10,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    ));
    
    _particleAnimation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(_particleController);
    
    _pulseAnimation = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));
    
    _slideController.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _floatingController.dispose();
    _particleController.dispose();
    _pulseController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _slides.length - 1) {
      HapticFeedback.selectionClick();
      _slideController.reset();
      _slideController.forward();
      _controller.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _previous() {
    if (_index > 0) {
      HapticFeedback.selectionClick();
      _slideController.reset();
      _slideController.forward();
      _controller.previousPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _toAuth() {
    HapticFeedback.lightImpact();
    Navigator.of(context).pushReplacementNamed(EntryPoint.routeName);
  }

  Widget _buildParticleSystem(Color color, int particleCount) {
    return AnimatedBuilder(
      animation: _particleAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(300, 300),
          painter: ParticlePainter(
            animation: _particleAnimation.value,
            color: color,
            particleCount: particleCount,
          ),
        );
      },
    );
  }

  Widget _buildSlideContent(Map<String, dynamic> slide, int index) {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - _slideAnimation.value)),
          child: Opacity(
            opacity: _slideAnimation.value.clamp(0.0, 1.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Particle background
                SizedBox(
                  width: 300,
                  height: 300,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildParticleSystem(slide['color'], slide['particles']),
                      // Floating icon container
                      AnimatedBuilder(
                        animation: _floatingAnimation,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _floatingAnimation.value),
                            child: AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _pulseAnimation.value,
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.mediumImpact();
                                      _slideController.reset();
                                      _slideController.forward();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(30),
                                      decoration: BoxDecoration(
                                        gradient: RadialGradient(
                                          colors: [
                                            slide['gradient'][0].withOpacity(0.2),
                                            slide['gradient'][1].withOpacity(0.1),
                                            Colors.transparent,
                                          ],
                                        ),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: slide['color'].withOpacity(0.3),
                                            blurRadius: 30,
                                            spreadRadius: 10,
                                          ),
                                        ],
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(25),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: slide['gradient'],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: slide['color'].withOpacity(0.4),
                                              blurRadius: 20,
                                              offset: const Offset(0, 10),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          slide['icon'],
                                          size: 80,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                // Title with gradient text
                ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: slide['gradient'],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds);
                  },
                  child: Text(
                    slide['title'],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    slide['desc'],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.black87,
                      height: 1.5,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentSlide = _slides[_index];
    
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              currentSlide['gradient'][0].withOpacity(0.1),
              currentSlide['gradient'][1].withOpacity(0.05),
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with progress
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Text(
                      '${_index + 1} of ${_slides.length}',
                      style: TextStyle(
                        color: currentSlide['color'],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _toAuth,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.black54,
                      ),
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              
              // Main content
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) {
                    setState(() => _index = i);
                    _slideController.reset();
                    _slideController.forward();
                  },
                  itemBuilder: (context, i) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: _buildSlideContent(_slides[i], i),
                    );
                  },
                ),
              ),
              
              // Interactive page indicators
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (i) => GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _controller.animateToPage(
                          i,
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        width: _index == i ? 40 : 12,
                        height: 12,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: _index == i
                              ? LinearGradient(colors: currentSlide['gradient'])
                              : null,
                          color: _index == i ? null : Colors.black26,
                          boxShadow: _index == i
                              ? [
                                  BoxShadow(
                                    color: currentSlide['color'].withOpacity(0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Previous button
                    if (_index > 0)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _previous,
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('Previous'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: currentSlide['color'],
                            side: BorderSide(color: currentSlide['color']),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      )
                    else
                      const Expanded(child: SizedBox()),
                    
                    const SizedBox(width: 16),
                    
                    // Next/Get Started button
                    Expanded(
                      flex: 2,
                      child: (_index < _slides.length - 1)
                          ? ElevatedButton.icon(
                              onPressed: _next,
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: const Text('Next'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: currentSlide['color'],
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                elevation: 8,
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: currentSlide['gradient']),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: currentSlide['color'].withOpacity(0.4),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: _toAuth,
                                icon: const Icon(Icons.rocket_launch_rounded),
                                label: const Text('Get Started'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  final double animation;
  final Color color;
  final int particleCount;

  ParticlePainter({
    required this.animation,
    required this.color,
    required this.particleCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    for (int i = 0; i < particleCount; i++) {
      final angle = (2 * math.pi * i / particleCount) + animation;
      final distance = radius * (0.5 + 0.5 * math.sin(animation * 2 + i));
      
      final x = center.dx + distance * math.cos(angle);
      final y = center.dy + distance * math.sin(angle);
      
      final particleSize = (2 + 3 * math.sin(animation * 3 + i)).abs().clamp(1.0, 8.0);
      
      final opacity = (0.2 + 0.3 * math.sin(animation + i)).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        particleSize,
        paint..color = color.withOpacity(opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}