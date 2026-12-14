import 'package:flutter/widgets.dart';

/// Token radius sudut Immuno: seimbang, bersih, dan tidak terlalu membulat.
abstract final class AppRadius {
  static const double full = 999;
  static const double chip = 999;
  static const double card = 12;
  static const double item = 12;
  static const double control = 10;
  static const double switchTrack = 13;
  static const double small = 8;
  static const double grid = 10;
  static const double badge = 9;
  static const double bubbleTail = 4;

  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
  static const BorderRadius chipAll = BorderRadius.all(Radius.circular(chip));
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius itemAll = BorderRadius.all(Radius.circular(item));
  static const BorderRadius controlAll = BorderRadius.all(
    Radius.circular(control),
  );
  static const BorderRadius switchAll = BorderRadius.all(
    Radius.circular(switchTrack),
  );
  static const BorderRadius smallAll = BorderRadius.all(Radius.circular(small));
  static const BorderRadius gridAll = BorderRadius.all(Radius.circular(grid));
  static const BorderRadius badgeAll = BorderRadius.all(Radius.circular(badge));

  static const BorderRadius bubbleSelf = BorderRadius.only(
    topLeft: Radius.circular(card),
    topRight: Radius.circular(card),
    bottomLeft: Radius.circular(card),
    bottomRight: Radius.circular(bubbleTail),
  );

  static const BorderRadius bubbleOther = BorderRadius.only(
    topLeft: Radius.circular(card),
    topRight: Radius.circular(card),
    bottomLeft: Radius.circular(bubbleTail),
    bottomRight: Radius.circular(card),
  );
}
