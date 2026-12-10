import 'dart:async';
import 'package:flutter/material.dart';

class _BannerItem {
  final String title;
  final String subtitle;
  final String image;
  final Color color;
  const _BannerItem(this.title, this.subtitle, this.image, this.color);
}

class HomeBanner extends StatefulWidget {
  const HomeBanner({super.key});

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  static const _items = [
    _BannerItem(
      "Looking for\nSpecialist Doctors?",
      "Schedule an appointment with\nour top doctors.",
      "assets/images/doctor1_bannar.png",
      Color(0xff47a19c),
    ),
    _BannerItem(
      "Book in a few taps",
      "Pick a day and time that suits you.",
      "assets/images/doctor2_bannar.png",
      Color(0xFF7B93C9),
    ),
    _BannerItem(
      "Find care near you",
      "Explore hospitals and clinics on the map.",
      "assets/images/doctor3_bannar.png",
      Color(0xFFC9917B),
    ),
  ];

  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_index + 1) % _items.length;
      _controller.animateToPage(
        next,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _items.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => _Slide(item: _items[i]),
          ),
          Positioned(
            left: 18,
            bottom: 10,
            child: Row(
              children: [
                for (int i = 0; i < _items.length; i++)
                  AnimatedContainer(
                    duration: Duration(milliseconds: 250),
                    margin: EdgeInsets.only(right: 4),
                    width: i == _index ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: i == _index ? 1 : 0.5,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  final _BannerItem item;
  const _Slide({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: item.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, 18, 0, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    item.subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 130,
            height: double.infinity,
            child: Image.asset(item.image, fit: BoxFit.cover),
          ),
        ],
      ),
    );
  }
}
