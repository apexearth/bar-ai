// A gesture's line laid out as BAR's own tools do it (docs/gestures.md); tools/gesture.py the same. These place
// what the model drew; they choose nothing.
#pragma once
#include <vector>

namespace bl {

struct XZ {
    float x = 0, z = 0;
};

// customformations2: one spot per unit, evenly along the line through centre at angle ang, both ends included;
// units to spots by least total distance (whole-elmo distances, as the widget rounds them) up to `least` units, above it by
// no_cross, as the widget does (12-26: least distance takes 17 ms for 212 units and 0.8 s for 800, on the game's thread).
// Returns each unit's spot in the units' order; cost gets the total distance.
std::vector<XZ> formation(XZ centre, float gap, float ang, const std::vector<XZ>& starts, double* cost = nullptr, int least = 20);

// The widget's way for bigger groups (GetOrdersNoX): both sorted along the longest stretch among them and paired in that order, then
// pairs whose paths cross trade spots. Returns each unit's spot number. The widget stops after 10 ms; this after a count of checks.
std::vector<int> no_cross(const std::vector<XZ>& units, const std::vector<XZ>& spots);

// As BAR lays a line of buildings: n from the first, step elmos apart on the major axis of direction ang, the other
// axis following it on the 16-elmo build grid (tools/gesture.build_line).
std::vector<XZ> build_line(XZ first, float step, double ang, int n);

// As BAR lays a rectangle of buildings that is dragged: rows of n along the axis nearest to ang, every other one backwards,
// the next row `across` elmos on (tools/gesture.build_grid).
std::vector<XZ> build_grid(XZ first, float step, double ang, int n, int rows, float across);

// Least-cost assignment of rows to columns of a square cost matrix (n x n, row-major): col[row].
std::vector<int> assign_min(const std::vector<double>& cost, int n);

}  // namespace bl
