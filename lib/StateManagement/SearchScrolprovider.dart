import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';

class TextCarouselProvider extends ChangeNotifier {
  final List<String> _texts = [
    'Search Hello',
    'Search Business',
    'Search Company'
  ];
  int _currentIndex = 0;
  Timer? _timer;

  int get currentIndex => _currentIndex;
  List<String> get texts => _texts;

  void startAutoScroll() {
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      _currentIndex = (_currentIndex + 1) % _texts.length;
      notifyListeners();
    });
  }

  void stopAutoScroll() {
    _timer?.cancel();
  }

  @override
  void dispose() {
    stopAutoScroll();
    super.dispose();
  }
}

class VerticalCarouselText extends StatelessWidget {
  const VerticalCarouselText({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TextCarouselProvider>(context);

    return SizedBox(
      height: 25,
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: 600),
        transitionBuilder: (child, animation) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, 1), // Enter from bottom
              end: Offset(0, 0), // Stay in place
            ).animate(animation),
            child: child,
          );
        },
        child: Text(
          provider.texts[provider.currentIndex],
          key: ValueKey<int>(provider.currentIndex),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: Colors.grey[700],
          ),
        ),
      ),
    );
  }
}
