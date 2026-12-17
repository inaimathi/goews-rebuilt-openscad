include <BOSL2/std.scad>
include <constants.scad>
use <hanger_mount.scad>
use <hanger.scad>

/*
  GOEWS filament rack / rod rack  --  side-print (supportless) edition.

  Coordinate convention (model space):
    X = width along wall
    Y = projection out from wall
    Z = height

  WHY THIS VERSION EXISTS
  -----------------------
  The load path of a wall rack lives entirely in the Y-Z plane: the bar weight
  goes down through the saddle (Z), along the arm (Y), around the hinge between
  arm and backplate, up the backplate (Z) and into the cleats (Y pull-out).
  Printed base-down, the layers lie in X-Y, so the hinge and backplate are loaded
  straight across the layer lines. Printed on its SIDE the layers lie in Y-Z and
  the whole load path runs along the layers instead of through them.

  To print on the side with no supports, the part is built as one profile in the
  Y-Z plane extruded along X (a prism along the build direction), plus the few
  features that must change along X (collar notch, spine ridge, cleat tips),
  all of which use flanks of 45 degrees or less. Anything shaped like a thin
  plate with its normal along X (the old side gussets and centre spine) cannot be
  printed this way and has been replaced by full-width structure.

  print_orientation:
    "base"  -> as modelled (base down). Use for assembly checks / old behaviour.
    "left"  -> lies on its X=0 face, build direction +X   (supportless)
    "right" -> lies on its X=max face, build direction -X (supportless)

  bar_diameters / bar_notches indexing:
    include_middle_holder=true  : [back, middle, front]
    include_middle_holder=false : [back, front] or [back, ignored, front]
*/

/* [Print] */

// How the part is exported. left/right lie on the side, no supports.
print_orientation = "left"; // [base, left, right]

/* [Primary parameters] */

// Which GOEWS variant to use
variant = variant_thicker_cleats; // [0: Original, 1: Thicker cleats]

// Added to hanger fit, same idea as the GOEWS rebuilt parts
hanger_tolerance = 0.15;

// Add/remove center rod/bar holder
include_middle_holder = true;

// Rod/bar diameters in mm. Three entries means [back, middle, front].
bar_diameters = [25, 25, 25];

// Extra bottom thickness under each saddle, above the main base thickness.
// The floor under the bar bore is the thinnest section the whole load has to pass
// through, so this is the single most effective strength parameter. (Was 4.)
saddle_base_extra = 8;

/* [Holder notches] */

// Add centered collar/end-stop relief pockets to the saddles
bar_notches = [true, true, true];

// Width the bar's collar is free to move in, measured at the collar's own
// diameter. The flanked relief is sized so the collar stops at +/- half of this,
// exactly where the old flat-walled notch stopped it.
bar_notch_width = 10;

// Diameter of the flared collar on your bar ends (bar_end_diameter in
// filament_rack_bar.scad).
bar_collar_diameter = 28;

// Extra diameter for the collar relief
bar_notch_diameter_extra = 7;

// Flank angle of the collar relief walls, measured from the bar axis. 45 is the
// steepest that prints without support; lower angles are gentler on the bar's flare.
bar_notch_flank_angle = 45; // [30:5:45]

/* [Rack geometry] */

// Distance between rod/bar centers, front-to-back
bar_pitch = 80;

// Extra clearance around rods/bars
bar_clearance = 0.8;

// Wall thickness around the U-shaped cradles
holder_wall = 4;

// Extra lip above the rod centerline
holder_lip = 4;

// Base plate thickness
base_thickness = 8;

// Margin behind first holder and in front of last holder
back_margin = 8;
front_margin = 0;

// GOEWS hanger mount plate thickness
mount_plate_thickness = 8;

// Minimum GOEWS mount height. The actual height may be raised if needed.
mount_minimum_height = 100;

// Minimum GOEWS mount width. 42 gives one GOEWS plate unit; >42 snaps to more units.
mount_minimum_width = 42;

// Include the GOEWS bolt notch
mount_bolt_notch = true;

/* [Extra back cleats] */

// -1 = auto; 0 = only the default hanger_mount cleat row;
// positive values request that many extra rows, capped by available height.
extra_back_cleat_rows = -1; // [-1: Auto, 0: None, 1: One, 2: Two, 3: Three]

/* [Strength / printability] */

// Solid knee between backplate and rear saddle. This is the hinge reinforcement:
// it replaces the two side gussets, which cannot print on their side.
rear_knee = true;

// Height of the knee where it meets the backplate
knee_height = 82;

// Radius of the fillets in every inside corner of the side profile (stress relief)
fillet_inner = 4;

// Radius on outside corners of the side profile
round_outer = 1.5;

// Raised spine between saddles. Flanks are 45 degrees so it prints on its side.
center_connectors = true;
// Flat width at the top of the spine
connector_width = 18;
// Spine height above the base (max = (rack width - connector_width) / 2 at 45 deg)
connector_height = 12;
// How far the spine runs into each saddle
connector_overlap = 3;

// Fill the 0.25 mm per side GOEWS plate side tolerance on the mount plate (the part
// in front of the tile, y > 5.9; the cleats are not touched). This lets the plate's
// first layer sit on the bed when printing on the side. The plate then measures
// exactly 42 mm instead of 41.5 mm, so neighbouring racks touch with no gap. Set
// false for the exact original plate width (plate starts 0.25 mm above the bed).
plate_bed_fill = true;

// Side printing only: cut the rack off flush with the outermost cleat tips, so the
// cleat tip edge lies exactly on the bed and the cleats need no support. The rack
// becomes 2 * (plate_width - hanger_width) / 2 = 6.8 mm narrower (35.2 mm for one
// GOEWS unit). The cleats and everything between them are untouched. Ignored for
// print_orientation = "base".
trim_to_cleats = true;

front_stop_height = 6;
front_stop_thickness = 4;

/* [Undercarriage] */

// Underslung structure below the plate bottom. Printed on its side the profile is
// free to hang below the base, which deepens the beam that carries the bars and
// thickens the floor under every saddle without raising the bars.
undercarriage = true;
// How far the underside hangs below the bottom of the backplate, under the rear
// section and under every saddle
undercarriage_depth = 8;
// Depth between the saddles (0 = flat between saddles). Joined by 45 degree ramps.
undercarriage_between = 4;

/* [Wall buttress] */

// Optional diagonal strut from the underside down to a foot that bears on the wall
// (tile) face below the rack. Compression only: it moves the point where the rack
// pushes on the wall lower, which cuts the pull on the cleats and the moment in the
// hinge. It needs tile/wall below the rack's bottom edge for the foot to rest on.
buttress = false;
// Distance from the bottom of the backplate down to the bottom of the foot
buttress_drop = 50;
// Strut thickness
buttress_thickness = 10;
// Height and depth (away from the wall) of the foot pad
buttress_foot_height = 20;
buttress_foot_depth = 8;
// Gap between foot and wall face. The plate itself seats at the tile face; a small
// gap means the foot only takes load once the rack deflects. 0 = touching.
buttress_clearance = 0.1;
// Where the strut meets the underside (y from the wall). -1 = middle saddle.
buttress_attach_y = -1;
// Wall face the foot bears on, measured from the cleat datum (y). -1 = the tile
// face, i.e. the rear face of the mount plate. To reach the real wall behind the
// tiles when the rack is on the bottom tile row, lower it by the tile thickness
// (6 mm in GOEWS).
buttress_wall_y = -1;

/* [Hidden] */

$fa = 0.5;
$fs = 0.5;
eps = 0.01;

function _vlast(v, i, fallback) =
  len(v) == 0
    ? fallback
    : v[i < len(v) ? i : len(v) - 1];

function _slot_value(v, slot, include_middle, fallback) =
  include_middle
    ? _vlast(v, slot, fallback)
    : (
        len(v) == 2
          ? _vlast(v, slot == 0 ? 0 : 1, fallback)
          : _vlast(v, slot, fallback)
      );

function _bar_diameter(v, slot, include_middle) =
  _slot_value(v, slot, include_middle, 22);

function _bar_notch(v, slot, include_middle) =
  _slot_value(v, slot, include_middle, true);

function _max3(a, b, c) = max(a, max(b, c));

function _holder_inner_for(d, clearance, notch_active, notch_extra) =
  d + clearance + (notch_active ? notch_extra : 0);

function _holder_od_for(d, clearance, wall, notch_active, notch_extra) =
  _holder_inner_for(d, clearance, notch_active, notch_extra) + 2 * wall;

function _holder_height_for(d, clearance, wall, base, lip, notch_active, notch_extra) =
  base + _holder_inner_for(d, clearance, notch_active, notch_extra) / 2 + wall + lip;

// ---------------------------------------------------------------------------
// Extrusion helpers
// ---------------------------------------------------------------------------

// 2D shape in (Y, Z) -> prism along X from x0, length w.
module yz_prism(x0, w) {
  multmatrix([
    [0, 0, 1, x0],
    [1, 0, 0, 0],
    [0, 1, 0, 0],
    [0, 0, 0, 1]
  ])
    linear_extrude(height = w)
      children();
}

// 2D shape in (X, Z) -> prism along Y from y0, length l.
module xz_prism(y0, l) {
  multmatrix([
    [1, 0, 0, 0],
    [0, 0, 1, y0],
    [0, 1, 0, 0],
    [0, 0, 0, 1]
  ])
    linear_extrude(height = l)
      children();
}

// Fillet inside corners with r_in, round outside corners with r_out.
module profile_fillet(r_in, r_out) {
  offset(r = r_out) offset(delta = -r_out)
    offset(r = -r_in) offset(delta = r_in)
      children();
}

// ---------------------------------------------------------------------------
// Bar tunnel cuts
// ---------------------------------------------------------------------------

// Constant section: round bore plus open top. Prism along X.
module bar_tunnel_prism(inner, zc, x0, w, cut_height) {
  yz_prism(x0, w) {
    translate([0, zc]) circle(d = inner);
    // 0.02 mm wider than the bore so the two outlines never share a tangent line
    translate([-inner / 2 - 0.01, zc]) square([inner + 0.02, cut_height]);
  }
}

// Collar relief with flanks. Axis along X, centered at x = 0 (caller translates).
//   r1 = bore radius, r2 = relief radius, hw = half width at full diameter,
//   run = axial length of each flank, angle = flank angle from the axis.
// The flanks run 0.05 mm past the bore so the cut crosses the bore surface instead
// of touching it edge-on (keeps the mesh clean in every orientation).
module bar_collar_relief(r1, r2, hw, run, zc, cut_height, angle = 45) {
  sink = 0.05;
  ext = sink / tan(angle);
  ri = r1 - sink;
  he = hw + run + ext;

  // Round part: revolve the trapezoid around the bar axis.
  translate([0, 0, zc])
    rotate([0, 90, 0])
      rotate_extrude($fn = 96)
        polygon([
          [0, -he],
          [ri, -he],
          [r2, -hw],
          [r2, hw],
          [ri, he],
          [0, he]
        ]);

  // Open-top part: the same trapezoid, seen from above, extruded upward.
  translate([0, 0, zc])
    linear_extrude(height = cut_height)
      polygon([
        [-he, -ri],
        [-hw, -r2],
        [hw, -r2],
        [he, -ri],
        [he, ri],
        [hw, r2],
        [-hw, r2],
        [-he, ri]
      ]);
}

// ---------------------------------------------------------------------------
// Extra cleat rows (unchanged from the original)
// ---------------------------------------------------------------------------

module extra_back_hanger_rows(
  minimum_width = 42,
  mount_height = 74,
  variant = variant_thicker_cleats,
  hanger_tolerance = 0.15,
  requested_rows = -1
) {
  units = minimum_width ? get_hanger_units_from_width(minimum_width) : 1;

  // hanger_plate_unit() places the built-in/top hanger at Z = extend_bottom.
  top_row_z = max(0, mount_height - plate_height);

  // Vertically aligned cleats need to skip one GOEWS hex row.
  vertical_cleat_pitch = 2 * grid_tile_height;

  auto_rows = floor(top_row_z / vertical_cleat_pitch);

  row_count = requested_rows < 0
    ? auto_rows
    : min(requested_rows, auto_rows);

  if (row_count > 0) {
    for (row = [1 : row_count]) {
      row_z = top_row_z - row * vertical_cleat_pitch;

      if (row_z >= 0) {
        for (i = [0 : units - 1]) {
          translate([
            i * plate_width + (plate_width - hanger_width) / 2,
            0,
            row_z
          ])
            hanger(
              variant = variant,
              hanger_tolerance = hanger_tolerance,
              extended_bottom = row_z > 0
            );
        }
      }
    }
  }
}

// ---------------------------------------------------------------------------
// The rack
// ---------------------------------------------------------------------------

module goews_filament_rack(
  include_middle_holder = true,
  bar_diameters = [22, 22, 22],
  bar_notches = [true, true, true],
  bar_notch_width = 5,
  bar_notch_diameter_extra = 7,
  bar_notch_flank_angle = 45,
  bar_collar_diameter = 28,

  variant = variant_thicker_cleats,
  hanger_tolerance = 0.15,

  bar_pitch = 42,
  bar_clearance = 0.8,
  holder_wall = 4,
  holder_lip = 4,

  base_thickness = 5,
  back_margin = 10,
  front_margin = 8,

  mount_plate_thickness = 8,
  mount_minimum_height = 74,
  mount_minimum_width = 42,
  mount_bolt_notch = true,

  extra_back_cleat_rows = -1,

  front_stop_height = 6,
  front_stop_thickness = 4,

  rear_knee = true,
  knee_height = 82,
  fillet_inner = 4,
  round_outer = 1.5,

  center_connectors = true,
  connector_width = 18,
  connector_height = 12,
  connector_overlap = 3
) {
  d = [for (i = [0 : 2]) _bar_diameter(bar_diameters, i, include_middle_holder)];
  n = [for (i = [0 : 2])
        _bar_notch(bar_notches, i, include_middle_holder)
        && bar_notch_width > 0 && bar_notch_diameter_extra > 0];

  saddle_base_thickness = base_thickness + saddle_base_extra;

  od = [for (i = [0 : 2])
    _holder_od_for(d[i], bar_clearance, holder_wall, n[i], bar_notch_diameter_extra)];
  h = [for (i = [0 : 2])
    _holder_height_for(d[i], bar_clearance, holder_wall, saddle_base_thickness,
                       holder_lip, n[i], bar_notch_diameter_extra)];

  holder_od_max = include_middle_holder ? _max3(od[0], od[1], od[2]) : max(od[0], od[2]);
  saddle_height = include_middle_holder ? _max3(h[0], h[1], h[2]) : max(h[0], h[2]);

  rack_width = get_hanger_plate_width(mount_minimum_width);

  // hanger_mount/hanger_plate build positive Y from the rear hanger.
  plate_front_y =
    hanger_thickness
    + get_hanger_plate_offset(variant, hanger_tolerance)
    + mount_plate_thickness;

  rack_projection = back_margin + holder_od_max + 2 * bar_pitch + front_margin;
  y_front = plate_front_y + rack_projection;

  first_holder_y = plate_front_y + back_margin + holder_od_max / 2;
  yc = [first_holder_y, first_holder_y + bar_pitch, first_holder_y + 2 * bar_pitch];

  // Saddle slots used for the three bars (index 1 skipped if no middle holder)
  slots = include_middle_holder ? [0, 1, 2] : [0, 2];

  mount_height = max(mount_minimum_height, saddle_height + 12);

  zc = [for (i = [0 : 2]) saddle_base_thickness + (d[i] + bar_clearance) / 2];
  inner = [for (i = [0 : 2]) d[i] + bar_clearance];

  r_relief = [for (i = [0 : 2]) (inner[i] + bar_notch_diameter_extra) / 2];
  flank_run = (bar_notch_diameter_extra / 2) / tan(bar_notch_flank_angle);
  // Half width of the flat part of the relief, chosen so the flank crosses the
  // collar's radius exactly at +/- bar_notch_width / 2.
  relief_hw = [for (i = [0 : 2])
    max(0, bar_notch_width / 2
           - (r_relief[i] - bar_collar_diameter / 2) / tan(bar_notch_flank_angle))];

  // Knee geometry: from the backplate face down to the rear saddle's slot edge.
  slot_edge_y = yc[0] - inner[0] / 2;
  // Stay below the bolt-head pocket at the top of the plate (its lowest point is
  // about mount_height - 10).
  knee_top = min(knee_height, mount_height - 14);
  plate_profile_top = min(knee_top + 12, mount_height - 11);

  // 45-degree flank spine (X-Z section)
  spine_h = min(connector_height, (rack_width - connector_width) / 2);
  pairs = include_middle_holder ? [[0, 1], [1, 2]] : [[0, 2]];
  roof_h = min(spine_h + fillet_inner, rack_width / 2);

  // Side filler for the 0.25 mm GOEWS plate side tolerance: keeps the plate's
  // first layer on the bed when printing on a side.
  side_fill = (plate_bed_fill && _trim == 0) ? plate_side_tolerance : 0;

  // Side profile (Y,Z) of everything that is a prism along X. With ridge_band
  // the gaps between saddles are filled up to the spine height so the fillets
  // form against the saddle walls; the 3D ridge is cut out of that.
  module rack_profile(ridge_band) {
    profile_fillet(fillet_inner, round_outer) {
      // arm / base
      translate([plate_front_y - 2, 0])
        square([rack_projection + 2, base_thickness]);

      // front stop
      if (front_stop_height > 0)
        translate([y_front - front_stop_thickness, 0])
          square([front_stop_thickness, base_thickness + front_stop_height]);

      // saddle blocks (the tunnels are cut afterwards)
      for (i = slots)
        translate([yc[i] - od[i] / 2, 0])
          square([od[i], h[i]]);

      // backplate (overlapping the real plate) so the hinge gets a fillet
      translate([plate_front_y - mount_plate_thickness, 0])
        square([mount_plate_thickness, plate_profile_top]);

      // knee: solid web from backplate to the rear saddle
      if (rear_knee && knee_top > h[0])
        polygon([
          [plate_front_y - 1, 0],
          [plate_front_y - 1, knee_top],
          [plate_front_y, knee_top],
          [slot_edge_y, h[0]],
          [slot_edge_y, 0]
        ]);

      // undercarriage: underslung keel, deeper under every saddle
      if (undercarriage && undercarriage_depth > 0) {
        uD = undercarriage_depth;
        uB = min(undercarriage_between, uD);
        ramp = uD - uB;
        under = concat(
          [[plate_front_y, -uD]],
          [for (k = [0 : len(slots) - 1])
            each concat(
              [[yc[slots[k]] - od[slots[k]] / 2, -uD],
               [yc[slots[k]] + od[slots[k]] / 2, -uD]],
              k < len(slots) - 1
                ? [[yc[slots[k]] + od[slots[k]] / 2 + ramp, -uB],
                   [yc[slots[k + 1]] - od[slots[k + 1]] / 2 - ramp, -uB]]
                : [])],
          [[y_front, -uD]]);
        polygon(concat([[plate_front_y, 1]], under, [[y_front, 1]]));
      }

      // wall buttress: strut + foot pad
      if (buttress && buttress_drop > buttress_foot_height) {
        w_y = (buttress_wall_y < 0 ? plate_front_y - mount_plate_thickness : buttress_wall_y)
              + buttress_clearance;
        att_y = buttress_attach_y >= 0 ? buttress_attach_y
              : (include_middle_holder ? yc[1] : (yc[0] + yc[2]) / 2);
        t = buttress_thickness;
        top_z = undercarriage ? -undercarriage_depth / 2 : base_thickness / 2;
        // foot pad: flat face on the wall plane
        translate([w_y, -buttress_drop])
          square([buttress_foot_depth, buttress_foot_height]);
        // strut
        hull() {
          translate([w_y + buttress_foot_depth + t / 2 - 1, -buttress_drop + t / 2])
            circle(r = t / 2);
          translate([att_y, top_z]) circle(r = t / 2);
        }
      }

      // spine band between saddles
      if (ridge_band)
        for (p = pairs) {
          y_a = yc[p[0]] + od[p[0]] / 2 - connector_overlap;
          y_b = yc[p[1]] - od[p[1]] / 2 + connector_overlap;
          if (y_b > y_a)
            translate([y_a, 0]) square([y_b - y_a, base_thickness + spine_h]);
        }
    }
  }

  difference() {
    union() {
      // GOEWS cleat/hanger support.
      hanger_mount(
        holes = [],
        plate_thickness = mount_plate_thickness,
        minimum_width = mount_minimum_width,
        minimum_height = mount_height,
        bolt_notch = mount_bolt_notch,
        bolt_notch_thickness = default_plate_thickness,
        hanger_tolerance = hanger_tolerance,
        variant = variant
      );

      // Extra vertical cleat rows, when the backing plate is tall enough.
      extra_back_hanger_rows(
        minimum_width = mount_minimum_width,
        mount_height = mount_height,
        variant = variant,
        hanger_tolerance = hanger_tolerance,
        requested_rows = extra_back_cleat_rows
      );

      // 0.02 mm weld skin across the cleat/plate contact plane. The GOEWS parts meet
      // face-to-face with zero overlap; this makes the STL one shell in every
      // orientation. It stays clear of the bolt notch at the top of the plate.
      translate([plate_width / 2 - 15, plate_front_y - mount_plate_thickness - 0.02, 0])
        cube([30, 0.04 + eps, mount_height - 12]);

      // Plate side fillers (see side_fill above).
      if (side_fill > 0) {
        for (x0 = [0, rack_width - side_fill])
          translate([x0, plate_front_y - mount_plate_thickness, 0])
            cube([side_fill, mount_plate_thickness, mount_height - plate_outer_radius]);
      }

      // ---- Main body: ONE side profile, extruded along X ----------------
      yz_prism(0, rack_width)
        rack_profile(false);

      // ---- Spine ridges between saddles (45-degree flanks) --------------
      // The ridge is cut from the same filleted side profile (so it blends into
      // the saddle walls with the same radius as everything else), then trimmed
      // to a 45-degree roof so it prints without support.
      if (center_connectors && spine_h > 0)
        intersection() {
          difference() {
            yz_prism(0, rack_width) rack_profile(true);
            yz_prism(-1, rack_width + 2) rack_profile(false);
          }
          // 45-degree roof; it reaches fillet_inner above the spine top so the
          // fillets against the saddle walls are not clipped.
          xz_prism(-1, y_front + 2)
            polygon([
              [0, base_thickness - 1],
              [rack_width, base_thickness - 1],
              [rack_width, base_thickness],
              [rack_width - roof_h, base_thickness + roof_h],
              [roof_h, base_thickness + roof_h],
              [0, base_thickness]
            ]);
        }
    }

    // ---- Bar tunnels: bore + open top, then collar relief ---------------
    for (i = slots) {
      cut_h = mount_height + saddle_height + 10;

      translate([0, yc[i], 0])
        bar_tunnel_prism(inner[i], zc[i], -eps, rack_width + 2 * eps, cut_h);

      if (n[i])
        translate([rack_width / 2, yc[i], 0])
          bar_collar_relief(
            inner[i] / 2, r_relief[i],
            relief_hw[i], flank_run,
            zc[i], cut_h, bar_notch_flank_angle
          );
    }
  }
}

// ---------------------------------------------------------------------------
// Orientation for export
// ---------------------------------------------------------------------------

// Lowest point of the model below z=0 (undercarriage / buttress)
_below = max(
  (undercarriage ? undercarriage_depth : 0),
  (buttress ? buttress_drop : 0));

module oriented(width, height) {
  // On its side everything below z=0 is lifted so the print frame stays positive.
  if (print_orientation == "left")
    // (x,y,z) -> (y, z, x): X=0 face on the bed
    multmatrix([[0, 1, 0, 0], [0, 0, 1, 0], [1, 0, 0, 0], [0, 0, 0, 1]])
      children();
  else if (print_orientation == "right")
    // (x,y,z) -> (y, H - z, W - x): X=max face on the bed
    multmatrix([[0, 1, 0, 0], [0, 0, -1, height], [-1, 0, 0, width], [0, 0, 0, 1]])
      children();
  else
    children();
}

_rack_width = get_hanger_plate_width(mount_minimum_width);
_rack_height = max(
  mount_minimum_height,
  (include_middle_holder
    ? max([for (i = [0 : 2])
        _holder_height_for(_bar_diameter(bar_diameters, i, include_middle_holder),
          bar_clearance, holder_wall, base_thickness + saddle_base_extra, holder_lip,
          _bar_notch(bar_notches, i, include_middle_holder) && bar_notch_width > 0,
          bar_notch_diameter_extra)])
    : 0) + 12);

_trim = (trim_to_cleats && print_orientation != "base")
  ? (plate_width - hanger_width) / 2 : 0;

_zlift = print_orientation == "base" ? 0 : _below;

oriented(_rack_width - 2 * _trim, _rack_height + _zlift)
translate([-_trim, 0, _zlift])
intersection() {
  translate([_trim, -1, -1000]) cube([_rack_width - 2 * _trim, 1000, 2000]);
  goews_filament_rack(
    include_middle_holder = include_middle_holder,
    bar_diameters = bar_diameters,
    bar_notches = bar_notches,
    bar_notch_width = bar_notch_width,
    bar_notch_diameter_extra = bar_notch_diameter_extra,
    bar_notch_flank_angle = bar_notch_flank_angle,
    bar_collar_diameter = bar_collar_diameter,

    variant = variant,
    hanger_tolerance = hanger_tolerance,

    bar_pitch = bar_pitch,
    bar_clearance = bar_clearance,
    holder_wall = holder_wall,
    holder_lip = holder_lip,

    base_thickness = base_thickness,
    back_margin = back_margin,
    front_margin = front_margin,

    mount_plate_thickness = mount_plate_thickness,
    mount_minimum_height = mount_minimum_height,
    mount_minimum_width = mount_minimum_width,
    mount_bolt_notch = mount_bolt_notch,

    extra_back_cleat_rows = extra_back_cleat_rows,

    front_stop_height = front_stop_height,
    front_stop_thickness = front_stop_thickness,

    rear_knee = rear_knee,
    knee_height = knee_height,
    fillet_inner = fillet_inner,
    round_outer = round_outer,

    center_connectors = center_connectors,
    connector_width = connector_width,
    connector_height = connector_height,
    connector_overlap = connector_overlap
  );
}
