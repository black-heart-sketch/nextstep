  import 'package:flutter/material.dart';
import 'package:nextstep/ui/entry_point.dart';
import 'package:nextstep/ui/widgets/colorRole.dart';

Widget buildAnimatedSectionHeader({required AnimationController staggerController,required String title,required IconData icon,required UserRole currentUserRole}) {
    return AnimatedBuilder(
      animation: staggerController,
      builder: (context, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: staggerController,
            curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
          )),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: getGradientColorsForRole(currentUserRole)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }