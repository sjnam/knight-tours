# Celtic Knight's Tours

<p align="center">
  <img src="celtic.png" width="280" alt="Celtic knight's tours">
</p>

This MetaPost package redraws the ten wall hangings in photo
[KTg](https://cs.stanford.edu/~knuth/KTg.jpg) of Donald E. Knuth's
[knight's tour gallery](https://cs.stanford.edu/~knuth/knights.html), together with the
figures in Chapter 41, "Celtic Knight's Tours," of his book *Selected Papers on Fun and
Games*.

A Celtic tour draws the knight's path as a **cord woven alternately over and under**. If a
closed curve in the plane never passes through a point more than twice, its crossings can
always be made to alternate between over and under. Gauss recorded this fact, without proof,
in his notebook on December 30, 1844. So to get a knot, it's enough to follow the path and
label the crossings over, under, over, under as they come.

| File | What it does |
| --- | --- |
| [ktknot.mp](ktknot.mp) | Macro package that weaves a tour into a Celtic knot and draws it. Self-contained, with no TeX labels |
| [ktg.mp](ktg.mp) | Lists the ten tours and produces 22 figures |
| [Makefile](Makefile) | Build rules |
| [celtic.png](celtic.png) | The picture at the top, rendered from figure 22 by `make png` |

## Building

```sh
make          # ktg-1.pdf ... ktg-22.pdf
make png      # render figure 22 (the whole wall) as celtic.png (needs ImageMagick)
make clean
```

All you need is `mpost` and `mptopdf` from TeX Live. The figures have no TeX labels, so a
single `mptopdf ktg.mp` runs `mpost` and produces the PDFs as well.

## Usage

```metapost
input ktknot;

beginfig(1);
  walllook;  uu := 22bp;
  newtour;  K(0,1); K(2,0); K(1,2); ... ;
  showknot(false, true, true);
endfig;
```

The macro `K(x, y)` records the cells one at a time, in the order they are visited (`x` is the
column and `y` is the row, with rows growing downward). Then `showknot(closed, vert, grid)`
weaves them into a knot and places it.

| Argument | Meaning |
| --- | --- |
| `closed` | Whether the tour is closed. If true, the last cell leads back to the first; if false, each end gets a bead |
| `vert` | If true, the tour stands upright as recorded (as on the wall); if false, it is turned 90 degrees onto its side (as in the book) |
| `grid` | If true, the board's tile grid is drawn too |

`K` uses the cell size `uu` as soon as it records a cell, so `uu` **must be set before
`newtour`**.

There are two styles.

- `paperlook`: as printed in the book. Thin outlines on white paper, with turns as sharp as the
  points of a star.
- `walllook`: the wall hangings in the photo. White cord on black tiles, with corners rounded
  like those of a real cord.

A style only sets a batch of parameters, so any later assignment wins.

```metapost
walllook;  uu := 22bp;  brim := 0;                    % no margin; the grid runs to the edge
paperlook; uu := 26bp;  relief := 1.1;  cast := .05;  % make the cord stand out in relief
```

Parameters worth adjusting include the ribbon's half-width `hw`; the gap `gap` by which the
under strand is held back; `roundjoin`, which decides whether turns are rounded; the outer arc
radius `bend`; the light direction `lit`, with the matching depth effects `relief` and `cast`;
and the tiles' `seam`, `bevel`, and `tilephase`. Each one is explained at the beginning of
[ktknot.mp](ktknot.mp).

## Figures

Figures with adjacent numbers are usually the wall and book versions of the same tour.

| Number | Board | Tour | Source |
| --- | --- | --- | --- |
| 1–4 | 3×16, open | The one in the photo, out of the ten identified by Jelliss (1993). 3–4 are laid on their side | Top left; page 508 |
| 5–9 | 5×10, three closed | The three kinds of symmetry: rotational, Bergholtian, and reflective. 8–9 show all three side by side | Left column; Figure 20 |
| 10–11 | 6×6, closed | Euler's cycle (1759). 11 shows it with thin and thick cord side by side | Top right; Figure 5 |
| 12–13 | 8×8, closed | Found by Jelliss; 76 crossings | Second on the right; Figure 6 |
| 14–15 | 8×8, closed | The "most Celtic" cycle | Third on the right; Figure 19(a) |
| 16–17 | 8×8, closed | 60 of its 64 moves take part in x-shaped crossings | Fourth on the right; Figure 19(b) |
| 18–19 | 8×8, closed | 108 crossings, the most among all 18,941,491 Celtic tours | Fifth on the right; Figure 10 |
| 20–21 | 10×10, closed | Fourfold symmetry: unchanged by a 90-degree rotation | Bottom right |
| 22 | — | All ten on one wall, hung as in the photo | The whole of KTg.jpg |

What makes each tour special is described at length in the corresponding part of
[ktg.mp](ktg.mp).

## How the knot is woven

The macro `drawknot` does four things.

1. At each vertex, it finds the miter points on both sides of the ribbon.
2. It finds every place where two moves meet and sorts those places by distance along each move.
3. It follows the path, labeling the crossings alternately over and under. If the second visit to
   a crossing doesn't get the opposite label from the first, the tour can't be woven into a knot,
   and the macro reports it.
4. It cuts away the places where the path passes under, then draws a ribbon for each remaining
   piece.

Step 4 is the trick. Once the cuts are made, no two pieces overlap, so the drawing order doesn't
matter. The usual method paints upper strands over lower ones and depends on the background. This
one doesn't, so the same code works on white paper and on a black wall hanging.

The cuts are not perpendicular to the move but **parallel to the strand that passes over.** In
Knuth's figures, each of the under strand's two outlines runs until it touches the outline of the
over strand. The left and right sides of the under strand therefore stop at different distances,
and the cut is slanted.

## Matching the photo

The values for the wall style were fitted to the hangings in the photo.

- **Cord width** is about 0.11 of a cell.
- **Rounded corners** use a `bend` of 1.8. At 1.5 they were too sharp, and at 2.0 the tips were
  flat.
- **Tiles** are dark where row plus column is even and light where it is odd. What makes the grid
  visible is not the shading of the faces but their bright outlines. The gaps are fairly wide, and
  the four corners are only slightly rounded.
- **On the wall**, all ten hangings line up with the wall's own tile grid, to the cell. The
  mottling of the wall gets lighter near the hangings and clumps in 2×2 blocks, and the figure
  imitates that.

The three 5×10 tours in the left column are the same as those in the book's Figure 20, but they
hang in the order (b), (a), (c) from top to bottom.

## Who else uses this package

Two neighboring directories borrow the two styles and the background and grid macros (`setboard`,
`backdrop`, `gridboard`) from [ktknot.mp](ktknot.mp), so their figures match these hangings.
Moving or renaming the file breaks their builds.

- [long-and-skinny](../long-and-skinny/): strips three cells wide
- [noncross](../noncross/): cycles that never cross their own path
