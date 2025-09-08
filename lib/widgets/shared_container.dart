import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

class SharedContainer extends StatelessWidget {
  final Widget value;
  final String title;
  final HeroIcon icons;

  const SharedContainer({
    required this.title,
    required this.icons,
    required this.value,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.blue[800],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 20, right: 20),
        child: Row(
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.grey[100],
              ),
              child: HeroIcon(icons.icon, style: HeroIconStyle.solid, size: 28),
            ),
            Padding(
              padding: EdgeInsets.only(left: 20, right: 20),
              child: Text(
                title,
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
            Spacer(flex: 1),
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20),
              child: value,
            ),
          ],
        ),
      ),
    );
  }
}
