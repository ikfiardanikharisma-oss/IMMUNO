import 'package:flutter/widgets.dart';

/// Token jarak dan padding Immuno yang konsisten dan lega.
abstract final class AppSpacing {
  static const double screenH = 20;
  static const double headerBottom = 12;
  static const double gapSection = 14;
  static const double gapRow = 12;
  static const double gapCard = 10;
  static const double gapChip = 8;
  static const double gapIcon = 8;
  static const double cardPad = 16;
  static const double listItemPad = 14;
  static const double fieldGap = 6;

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 12;
  static const double lg = 18;
  static const double xl = 24;
  static const double xxl = 32;

  static const double navTop = 8;
  static const double navSide = 8;
  static const double navBottom = 14;

  static const double chipV = 8;
  static const double chipH = 14;
  static const double tagV = 4;
  static const double tagH = 10;
  static const double inputV = 13;
  static const double inputH = 14;
  static const double reactionV = 7;
  static const double reactionH = 12;
  static const double optionV = 14;
  static const double optionH = 14;
  static const double bubbleV = 10;
  static const double bubbleH = 14;
  static const double bubblePhotoPad = 6;
  static const double dateBlockV = 8;
  static const double tabV = 11;
  static const double buttonV = 13;
  static const double buttonH = 16;
  static const double badgeH = 5;
  static const double gridGap = 6;

  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: screenH,
  );
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenH,
    vertical: gapSection,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(cardPad);
  static const EdgeInsets listTilePadding = EdgeInsets.all(listItemPad);
  static const EdgeInsets headerPadding = EdgeInsets.fromLTRB(
    screenH,
    md,
    screenH,
    headerBottom,
  );
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    horizontal: chipH,
    vertical: chipV,
  );
  static const EdgeInsets tagPadding = EdgeInsets.symmetric(
    horizontal: tagH,
    vertical: tagV,
  );
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: inputH,
    vertical: inputV,
  );
  static const EdgeInsets reactionPadding = EdgeInsets.symmetric(
    horizontal: reactionH,
    vertical: reactionV,
  );
  static const EdgeInsets optionPadding = EdgeInsets.symmetric(
    horizontal: optionH,
    vertical: optionV,
  );
  static const EdgeInsets bubblePadding = EdgeInsets.symmetric(
    horizontal: bubbleH,
    vertical: bubbleV,
  );
  static const EdgeInsets bubblePhotoPadding = EdgeInsets.all(bubblePhotoPad);
  static const EdgeInsets dateBlockPadding = EdgeInsets.symmetric(
    vertical: dateBlockV,
    horizontal: xs,
  );
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    vertical: buttonV,
    horizontal: buttonH,
  );
  static const EdgeInsets chipRight = EdgeInsets.only(right: gapChip);
  static const EdgeInsets itemBottom = EdgeInsets.only(bottom: gapSection);
  static const EdgeInsets compactBottom = EdgeInsets.only(bottom: gapChip);
}
