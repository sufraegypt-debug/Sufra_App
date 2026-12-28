import 'package:material_ui/material_ui.dart';

/// Shape tokens from §4.3.
abstract final class AppRadii {
  static const double outerPanel = 24;
  static const double card = 16;
  static const double chip = 12;
  static const BorderRadius outerPanelRadius = BorderRadius.all(Radius.circular(outerPanel));
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(card));
  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(chip));
  static const RoundedRectangleBorder cardShape = RoundedRectangleBorder(
    borderRadius: cardRadius,
  );
  static const RoundedRectangleBorder chipShape = RoundedRectangleBorder(
    borderRadius: chipRadius,
  );
  static const StadiumBorder pill = StadiumBorder();
}

/// One soft shadow on hero cards and the floating cart bar (§4.3).
abstract final class AppShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}
