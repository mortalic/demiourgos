# Sewing organizer

A pincushion dish: a 150 mm round dish with a cushion cup in the middle and a
ring-shaped trough around it for spools, a thimble and small scissors. Inspired
by a thrown-pottery pincushion dish, redesigned for printing.

![preview](img/preview.png)

The purple dome in the preview is a stand-in for the fabric cushion; it is not
a printed part and is not in the STLs.

## What it does

- **Cushion cup** — 66 mm inside at the rim, narrowing 1.5 mm per side towards
  the floor, so the cushion wedges tighter the further it is pushed in.
- **Magnetic pin zone** — a 72° segment of the trough, fenced off by two low
  walls, with five 6.3 × 3 mm disc magnets under a 0.6 mm skin of floor. Loose
  pins dropped there stay there.
- **Scissor rest** — a scallop in the rim so scissors leaning on the edge don't
  slide round.
- **Push-out hole** — a 12 mm hole under the cushion, to poke it out from below
  when it needs re-covering.

## Print

| Part | File | Notes |
|---|---|---|
| Dish | `stl/sewing_organizer_dish.stl` | As oriented, no supports. 150 × 150 × 34 mm, about 112 cm³ solid. |
| Puck | `stl/sewing_organizer_puck.stl` | Flat, no supports. 61.5 mm × 5 mm. |

The magnet pockets open on the underside and bridge a 6.7 mm span, which needs
no support. Push the magnets in after printing with a drop of superglue. Pockets
are 6.7 mm across and 3.4 mm deep, so a 3 mm magnet sits 0.4 mm below the
underside.

## Make the cushion

1. Cut a fabric circle about 160 mm across.
2. Sew a running stitch about 6 mm in from the edge.
3. Lay the fabric face down, pile stuffing in the middle, and set the puck on
   top of the stuffing.
4. Pull the stitch tight so the fabric gathers under the puck, then knot it.
   The eight holes in the puck are there if you want to lace or glue the
   gather down.
5. Press the cushion into the cup, puck first.

## Change it

Everything is a parameter at the top of `sewing_organizer.scad`. The ones most
likely to need changing:

- `magnet_d`, `magnet_h`, `magnet_n` — for different magnets. `floor_t` must be
  at least `magnet_h + magnet_skin`.
- `puck_gap` — radial room for fabric around the puck (0.75 mm). Increase it
  for thick fabric.
- `fence_h = 0`, `notch_depth = 0`, `magnet_n = 0` — switch off the fences,
  the scissor rest or the magnets.
- `dish_d`, `dish_h`, `cup_id` — overall size.

## Status

First print (Troodon 300, Sunlu Marble PLA, OrcaSlicer) came out well, but the
6.5 mm magnet pockets were too tight for 6.3 mm magnets and needed heat to
seat them. Pockets are now 6.7 mm (`magnet_fit = 0.4`), not yet reprinted. The
cushion fit (`puck_gap`, `cup_taper`) is untested.
