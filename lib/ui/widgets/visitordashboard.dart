
import 'package:flutter/material.dart';
import 'package:nextstep/screens/universities.dart';
import 'package:nextstep/ui/widgets/buituniversitycard.dart';
import 'package:nextstep/ui/widgets/dasboardheader.dart';
import 'package:nextstep/ui/entry_point.dart';
import 'package:nextstep/api/universities/model.dart';


Widget buildVisitorDashboard({ required AnimationController staggerController, required List<University> recommendedUniversities, required UserRole currentUserRole}) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildEnhancedWelcomeCard(staggerController, recommendedUniversities),
        const SizedBox(height: 24),
        buildAnimatedSectionHeader(staggerController: staggerController, title: 'Explore Universities', icon: Icons.explore, currentUserRole: currentUserRole),
        const SizedBox(height: 16),
        ...recommendedUniversities.asMap().entries.map((entry) {
          return buildStaggeredUniversityCard(staggerController: staggerController, uni: entry.value, index: entry.key);
        }).toList(),
      ],
    );
  }


  Widget _buildEnhancedWelcomeCard(final AnimationController staggerController, final List<University> recommendedUniversities) {
    
    return AnimatedBuilder(
      animation: staggerController,
      builder: (context, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: staggerController,
            curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange[400]!, Colors.pink[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.rocket_launch,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Unlock Your Future',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Join thousands of students finding their perfect university match with AI-powered recommendations.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Sign Up Free',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Icon(Icons.play_arrow, size: 24),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }