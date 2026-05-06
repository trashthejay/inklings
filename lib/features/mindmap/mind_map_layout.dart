import 'dart:math' show sin, cos, pi, sqrt;

import '../../data/database/app_database.dart';

/// Radial ring capacities and radii.
const List<(int capacity, double radius)> _rings = [
  (1, 0),
  (6, 160),
  (12, 320),
  (20, 480),
  (28, 640),
];

const _center = (x: 1000.0, y: 1000.0);

/// Returns a (x, y) position record for each note id.
Map<int, (double, double)> computeLayout(
  List<Note> notes,
  List<Connection> connections,
) {
  if (notes.isEmpty) return {};

  // Place notes in rings.
  final positions = <int, (double, double)>{};
  int placed = 0;

  for (final (capacity, radius) in _rings) {
    final ringNotes = <Note>[];
    while (placed < notes.length && ringNotes.length < capacity) {
      ringNotes.add(notes[placed]);
      placed++;
    }

    if (ringNotes.isEmpty) break;

    if (radius == 0) {
      final note = ringNotes.first;
      final jx = sin(note.id * 2.3) * 20;
      final jy = cos(note.id * 1.7) * 20;
      positions[note.id] = (_center.x + jx, _center.y + jy);
    } else {
      for (int i = 0; i < ringNotes.length; i++) {
        final note = ringNotes[i];
        final angle = (2 * pi * i) / ringNotes.length;
        final jx = sin(note.id * 2.3) * 20;
        final jy = cos(note.id * 1.7) * 20;
        final x = _center.x + radius * cos(angle) + jx;
        final y = _center.y + radius * sin(angle) + jy;
        positions[note.id] = (x, y);
      }
    }

    if (placed >= notes.length) break;
  }

  // Handle overflow beyond ring 4+.
  while (placed < notes.length) {
    final note = notes[placed];
    final ringIndex = placed - (_rings.fold(0, (s, r) => s + r.$1) - _rings.last.$1);
    final capacity = 28;
    final radius = 640 + ((placed - _rings.fold(0, (s, r) => s + r.$1)) ~/ capacity + 1) * 160.0;
    final angle = (2 * pi * ringIndex) / capacity;
    final jx = sin(note.id * 2.3) * 20;
    final jy = cos(note.id * 1.7) * 20;
    positions[note.id] = (
      _center.x + radius * cos(angle) + jx,
      _center.y + radius * sin(angle) + jy,
    );
    placed++;
  }

  // Pull pass: 3 iterations nudging connected nodes closer.
  for (int iter = 0; iter < 3; iter++) {
    for (final conn in connections) {
      final posA = positions[conn.noteIdA];
      final posB = positions[conn.noteIdB];
      if (posA == null || posB == null) continue;

      final (ax, ay) = posA;
      final (bx, by) = posB;
      final dx = bx - ax;
      final dy = by - ay;

      double clamp(double v) => v < 50 ? 50 : (v > 1950 ? 1950 : v);

      positions[conn.noteIdA] = (clamp(ax + dx * 0.15), clamp(ay + dy * 0.15));
      positions[conn.noteIdB] = (clamp(bx - dx * 0.15), clamp(by - dy * 0.15));
    }
  }

  return positions;
}

/// Compute bounding box of placed nodes. Returns (minX, minY, maxX, maxY).
(double, double, double, double) computeBoundingBox(
  Map<int, (double, double)> positions,
) {
  if (positions.isEmpty) return (900, 900, 1100, 1100);
  double minX = double.infinity, minY = double.infinity;
  double maxX = double.negativeInfinity, maxY = double.negativeInfinity;
  for (final (x, y) in positions.values) {
    if (x < minX) minX = x;
    if (y < minY) minY = y;
    if (x > maxX) maxX = x;
    if (y > maxY) maxY = y;
  }
  return (minX, minY, maxX, maxY);
}

double dist(double x1, double y1, double x2, double y2) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  return sqrt(dx * dx + dy * dy);
}
