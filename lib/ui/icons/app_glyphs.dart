import 'dart:math' as math;

import 'package:prism_ui/icons/icons.dart';

/// App-specific stroke glyphs rendered with prism_ui's unified vector engine.
abstract final class AppGlyphs {
  static const networks = Glyph([
    GlyphCircle(12, 12, 8.5, role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(3.8, 12),
      GlyphVertex(20.2, 12),
    ], role: GlyphRole.detail),
    GlyphArc(12, 12, 8.5, -math.pi * 0.5, math.pi, role: GlyphRole.detail),
    GlyphCircle(12, 12, 3.6, role: GlyphRole.detail),
  ]);

  static const peers = Glyph([
    GlyphCircle(12, 5.5, 2.5),
    GlyphCircle(5.5, 17.5, 2.5),
    GlyphCircle(18.5, 17.5, 2.5),
    GlyphPolyline([
      GlyphVertex(10.7, 7.8),
      GlyphVertex(6.8, 15.2),
    ], role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(13.3, 7.8),
      GlyphVertex(17.2, 15.2),
    ], role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(8.1, 17.5),
      GlyphVertex(15.9, 17.5),
    ], role: GlyphRole.line),
  ]);

  static const settings = Glyph([
    GlyphCircle(12, 12, 3.2, role: GlyphRole.detail),
    GlyphCircle(12, 12, 7.5, role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(12, 2.5), GlyphVertex(12, 4.5)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(12, 19.5), GlyphVertex(12, 21.5)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(2.5, 12), GlyphVertex(4.5, 12)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(19.5, 12), GlyphVertex(21.5, 12)],
        role: GlyphRole.line),
  ]);

  static const add = Glyph([
    GlyphPolyline([GlyphVertex(12, 5), GlyphVertex(12, 19)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(5, 12), GlyphVertex(19, 12)],
        role: GlyphRole.line),
  ]);

  static const delete = Glyph([
    GlyphPolyline([GlyphVertex(4.5, 6.5), GlyphVertex(19.5, 6.5)],
        role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(9, 6.5),
      GlyphVertex(9, 4.2, 0.8),
      GlyphVertex(15, 4.2, 0.8),
      GlyphVertex(15, 6.5),
    ], role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(6.5, 6.5),
      GlyphVertex(7.3, 19.5, 1.5),
      GlyphVertex(16.7, 19.5, 1.5),
      GlyphVertex(17.5, 6.5),
    ], role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(10.2, 10.5), GlyphVertex(10.2, 16)],
        role: GlyphRole.detail),
    GlyphPolyline([GlyphVertex(13.8, 10.5), GlyphVertex(13.8, 16)],
        role: GlyphRole.detail),
  ]);

  static const edit = Glyph([
    GlyphPolyline([
      GlyphVertex(4.5, 19.5),
      GlyphVertex(5.8, 14.8),
      GlyphVertex(16.2, 4.4, 1.2),
      GlyphVertex(19.6, 7.8, 1.2),
      GlyphVertex(9.2, 18.2),
    ], closed: true),
  ]);

  static const refresh = Glyph([
    GlyphArc(12, 12, 7.5, -math.pi * 0.85, math.pi * 1.55,
        role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(16.2, 4.5),
      GlyphVertex(19.2, 7.5),
      GlyphVertex(15.2, 8.8),
    ], role: GlyphRole.line),
  ]);

  static const qrScan = Glyph([
    GlyphPolyline([
      GlyphVertex(4, 8.5),
      GlyphVertex(4, 4, 2),
      GlyphVertex(8.5, 4),
    ], role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(15.5, 4),
      GlyphVertex(20, 4, 2),
      GlyphVertex(20, 8.5),
    ], role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(20, 15.5),
      GlyphVertex(20, 20, 2),
      GlyphVertex(15.5, 20),
    ], role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(8.5, 20),
      GlyphVertex(4, 20, 2),
      GlyphVertex(4, 15.5),
    ], role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(6.5, 12), GlyphVertex(17.5, 12)],
        role: GlyphRole.line),
  ]);

  static const sun = Glyph([
    GlyphCircle(12, 12, 4.2),
    GlyphPolyline([GlyphVertex(12, 2.8), GlyphVertex(12, 5)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(12, 19), GlyphVertex(12, 21.2)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(2.8, 12), GlyphVertex(5, 12)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(19, 12), GlyphVertex(21.2, 12)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(5.5, 5.5), GlyphVertex(7, 7)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(17, 17), GlyphVertex(18.5, 18.5)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(18.5, 5.5), GlyphVertex(17, 7)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(7, 17), GlyphVertex(5.5, 18.5)],
        role: GlyphRole.line),
  ]);

  static const pureBlack = Glyph([
    GlyphBox(2, 3, 22, 17, 3, role: GlyphRole.line),
    GlyphBox(5.5, 6.5, 18.5, 13.5, 1.5, role: GlyphRole.detail),
    GlyphPolyline([GlyphVertex(12, 17), GlyphVertex(12, 21)]),
    GlyphPolyline([GlyphVertex(7.5, 21), GlyphVertex(16.5, 21)]),
  ]);

  static const palette = Glyph([
    GlyphCircle(12, 12, 8.5),
    GlyphCircle(9, 9.5, 1.3, role: GlyphRole.detail, solid: true),
    GlyphCircle(13.5, 8.5, 1.3, role: GlyphRole.detail, solid: true),
    GlyphCircle(16, 12.2, 1.3, role: GlyphRole.detail, solid: true),
    GlyphCircle(10, 14.8, 1.3, role: GlyphRole.detail, solid: true),
  ]);

  static const layers = Glyph([
    GlyphPolyline([
      GlyphVertex(12, 4),
      GlyphVertex(20, 8.5),
      GlyphVertex(12, 13),
      GlyphVertex(4, 8.5),
    ], closed: true),
    GlyphPolyline([
      GlyphVertex(4, 13),
      GlyphVertex(12, 17.5),
      GlyphVertex(20, 13),
    ], role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(4, 16.5),
      GlyphVertex(12, 21),
      GlyphVertex(20, 16.5),
    ], role: GlyphRole.line),
  ]);

  static const motion = Glyph([
    GlyphPolyline([
      GlyphVertex(4, 15.5),
      GlyphVertex(9.5, 8.5, 2),
      GlyphVertex(14.5, 15.5, 2),
      GlyphVertex(20, 8.5),
    ], role: GlyphRole.line),
  ]);

  static const liquidGlass = Glyph([
    GlyphBox(4, 5, 20, 19, 5),
    GlyphPolyline([
      GlyphVertex(8.2, 9.2),
      GlyphVertex(11.5, 7.6),
    ], role: GlyphRole.detail),
    GlyphCircle(15.2, 14.5, 2.2, role: GlyphRole.detail),
  ]);

  static const textScale = Glyph([
    GlyphPolyline([GlyphVertex(4.5, 6), GlyphVertex(14.5, 6)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(9.5, 6), GlyphVertex(9.5, 19)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(14, 11.5), GlyphVertex(20, 11.5)],
        role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(17, 11.5), GlyphVertex(17, 19)],
        role: GlyphRole.line),
  ]);

  static const style = Glyph([
    GlyphBox(4, 4, 11, 11, 2.5),
    GlyphBox(13, 4, 20, 11, 2.5),
    GlyphBox(4, 13, 11, 20, 2.5),
    GlyphCircle(16.5, 16.5, 3.5),
  ]);

  static const eyedropper = Glyph([
    GlyphPolyline([
      GlyphVertex(5, 19),
      GlyphVertex(8.5, 18.2),
      GlyphVertex(17.5, 9.2),
      GlyphVertex(14.8, 6.5),
      GlyphVertex(5.8, 15.5),
    ], closed: true),
    GlyphPolyline([GlyphVertex(13.2, 5.2), GlyphVertex(18.8, 10.8)],
        role: GlyphRole.line),
  ]);

  static const image = Glyph([
    GlyphBox(3.5, 4.5, 20.5, 19.5, 3),
    GlyphCircle(8.8, 9.5, 1.5, role: GlyphRole.detail, solid: true),
    GlyphPolyline([
      GlyphVertex(4.8, 17.5),
      GlyphVertex(10.2, 12.2, 1),
      GlyphVertex(13.5, 15.2, 1),
      GlyphVertex(16.2, 12.5, 1),
      GlyphVertex(19.5, 16.5),
    ], role: GlyphRole.detail),
  ]);

  static const flash = Glyph([
    GlyphPolyline([
      GlyphVertex(13.5, 3.5),
      GlyphVertex(6.5, 13),
      GlyphVertex(11.8, 13),
      GlyphVertex(10.5, 20.5),
      GlyphVertex(17.5, 11),
      GlyphVertex(12.2, 11),
    ], closed: true),
  ]);

  static const tiles = Glyph([
    GlyphBox(3.5, 3.5, 10.5, 10.5, 2.5),
    GlyphBox(13.5, 3.5, 20.5, 10.5, 2.5),
    GlyphBox(3.5, 13.5, 10.5, 20.5, 2.5),
    GlyphBox(13.5, 13.5, 20.5, 20.5, 2.5),
  ]);

  static const info = Glyph([
    GlyphCircle(12, 12, 8.5, role: GlyphRole.line),
    GlyphCircle(12, 8.2, 1.0, role: GlyphRole.detail, solid: true),
    GlyphPolyline([GlyphVertex(12, 11.2), GlyphVertex(12, 16.5)],
        role: GlyphRole.detail),
  ]);

  static const exit = Glyph([
    GlyphPolyline([
      GlyphVertex(10, 4.5),
      GlyphVertex(5.5, 4.5, 2),
      GlyphVertex(5.5, 19.5, 2),
      GlyphVertex(10, 19.5),
    ], role: GlyphRole.line),
    GlyphPolyline([GlyphVertex(10, 12), GlyphVertex(19.5, 12)],
        role: GlyphRole.line),
    GlyphPolyline([
      GlyphVertex(16, 8.5),
      GlyphVertex(19.5, 12),
      GlyphVertex(16, 15.5),
    ], role: GlyphRole.line),
  ]);
}
