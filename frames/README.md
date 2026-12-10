# Knuth's Nested Knight's Tour Frames

<p align="center">
  <img src="frames.png" width="600" alt="Knuth's nested knight's tour frames">
</p>

This is a reconstruction, read edge by edge from the picture, of the **nested frames** in the very
last picture ([KTf](https://cs.stanford.edu/~knuth/KTf.jpg)) of Donald E. Knuth's
[knight's tour gallery](https://cs.stanford.edu/~knuth/knights.html). Knuth writes:

> The wall to the left of the elevator on level 8 completes the exhibit by
> illustrating a brand-new kind of knight's tour, not previously studied: A set of
> *nested frames*, each only three cells wide. Here we see a 7×7 frame inside a
> 31×31 frame inside a 55×55 frame. Each larger frame is obtained from the
> next-smaller one by inserting four of the modules that were used in the frieze on
> level 4. For several days I feared that such tours would be impossible; but
> suddenly everything clicked into place.

Each of the three frames is a genuine closed knight's tour that runs all the way around a square
border three cells wide. This program reconstructs them, **verifies that they really are such
tours**, and draws the three around a common center. To tell them apart, the outer 55×55 frame is
red, the 31×31 is blue, and the inner 7×7 is green.

The neighboring [deco-frame](../deco-frame/) project does a different job. Its program, `frame`, is
a generator that builds new rectangular frames **of any size** from Knuth's star pattern. This one,
`frames`, reconstructs, verifies, and displays Knuth's **three original tours themselves**.

## Requirements

| Tool | Purpose |
| --- | --- |
| Go 1.26 or later | Runs `frames.go` |
| GWEB (`gtangle`, `gweave`) | Extracts the Go source and the TeX document from the `.gw` file |
| TeX Live (`mpost`, `mptopdf`, `luatex`) | MetaPost figures and typesetting |

There is no separate `go.mod` here; the program belongs to the module in the parent directory
(`github.com/sjnam/knight-frame`).

## Building

```sh
make         # gtangle → go run → mpost → mptopdf → gweave → luatex
make png     # render the wall version (frames-2.pdf) as frames.png (needs ImageMagick)
make wall    # draw the wall version in MetaPost alone, as nested-wall-1.pdf
make clean   # remove generated files
```

This produces the document `frames.pdf` (28 pages) and the picture of the nested frames,
`frames-1.pdf`.

To run only the program and see the results of the checks:

```sh
go run frames.go
```

```text
 7×7  frame:  48 cells, one closed knight's tour ✓, 0 modules per side
31×31 frame: 336 cells, one closed knight's tour ✓, 3 modules per side
55×55 frame: 624 cells, one closed knight's tour ✓, 7 modules per side
Motif check: 011-223-110-212-131-222 = knuthMod ✓ (102 edges in the window)
Construction check: knots of 31 and 55 agree, rebuilt frames match ✓
Material fingerprint: 74dc9931 (must equal the one frame prints)
7×7 lies outside: four knots pile up 70 edges (need 48; all of Knuth's are there)
7×7 candidates: 19 subsets of degree 2, 7 closed tours -- Knuth's is just one
Wrote the nested frames to frames.mp (7, 31, 55: three closed tours).
```

## How a tour is recorded

A tour is recorded as **a starting cell and a string of moves**. Each character of the string is the
number (`0`–`7`) of one of the knight's eight directions, so the string is a direct transcript of
the knight's steps around the frame.

```go
{cell{-6, -6}, "040573030550737575700346415212657520262750564737"}
```

To make it easy to draw the three frames around one center, the program uses **doubled
coordinates**. The center is the origin and the cells lie at even positions, so a knight's move is
twice its direction vector. The three strings have 48, 336, and 624 moves, which is exactly
`12N-36`, the number of cells in a border three cells wide.

## What is verified

- **Hamiltonicity**: the string of moves is expanded into cells, and every cell must appear exactly
  once.
- **Closure**: the last move must return to the starting cell.
- Every step is automatically a knight's move, because the string consists of direction numbers. So
  if the two conditions above hold, the result is a single closed knight's tour.
- **Motif**: the motif that Knuth gives for the level 4 frieze is decoded by the rules of Chapter 42
  and must give the same pattern as `knuthMod` (see "Where the module comes from" below).
- **Recursion**: Knuth's statement that the frames grow by inserting modules is confirmed. The tour
  is converted into a set of edges in board coordinates, and the program scans the top side for
  places where a whole module of the period-6 star pattern (`knuthMod`, 18 edges) is present. The
  counts per side are **0 → 3 → 7**, so larger frames have more modules. The smallest, 7×7, has no
  room for a whole module; it is the base case, in which the four corners interlock directly.

## Where the module comes from

Knuth says that the nested frames grow by inserting "the modules that were used in the frieze on
**level 4**." The motif of that level 4 frieze is given in the part of his gallery notes about a
**different level**,
[Level 3: Long and skinny tours](https://cs.stanford.edu/~knuth/knights.html):

> One can verify that, on level 4, 2*n* copies of the motif `011-223-110-212-131-222` will
> give a 3×(12*n*+14) cycle.

There are six groups, so this is **a 3×6 block with 18 cells**. A closed tour has two edges at every
cell, so the number of edges in one period equals the number of cells, which agrees with the **18**
edges of `knuthMod` read off the picture. The side lengths 7 → 31 → 55 also grow by **24 cells** each
time. That is **four** modules of 6 cells, just as he says: "inserting **four** of the modules."

### Decoding the motif for a direct comparison

The notation is defined in Chapter 42, "Long and Skinny Knight's Tours," of his book *Selected Papers
on Fun and Games*. Chapter 42 treats a 3×n tour as a **state machine that appends one column at a
time**. For each new column, a three-digit number *abc* records which edges enter its three cells,
and the values within each digit add up (page 514).

| Digit | `+1` | `+2` |
| --- | --- | --- |
| *a* → (0,j) | (1,j−2)—(0,j) | (2,j−1)—(0,j) |
| *b* → (1,j) | (0,j−2)—(1,j) | (2,j−2)—(1,j) |
| *c* → (2,j) | (0,j−1)—(2,j) | (1,j−2)—(2,j) |

A knight can enter a new column in only these six ways, so nothing is missing. (`+4` is an edge to the
virtual vertex ∞, which handles the two ends of an open tour, so it doesn't occur in closed tours.)

Decoding `011-223-110-212-131-222` by these rules gives exactly **18** edges per period, and the
pattern is **identical to the one made from `knuthMod` except for a shift of columns**. No rotation or
reflection is needed. The program confirms this on every run and stops immediately if there is a
mismatch.

So `knuthMod` now rests on **two sources**: what was read off Knuth's picture, and what was decoded
from the string he wrote down himself. The two agree.

Incidentally, **level 8 has a frieze of its own** (motif `133-122-011-023-131-110-231-223-001-101`, a
3×(10*n*+20) cycle). It is *above the door* of the elevator, whereas the nested frames treated here
are a different work, on the *wall to the left* on the same level.

## Checking the construction: two programs watching each other

The neighboring [deco-frame](../deco-frame/) builds frames of **new sizes** from Knuth's pattern. The
tours read off here are the **reference data** for testing whether that construction is right. In
fact, this comparison is how I discovered that `frame` was at first building the corners incorrectly.

So I put the comparison into the program. It removes the modules from Knuth's tours, **extracts the
corner knots by itself** from what remains, rebuilds the frames from them, and compares the results
with the originals.

1. The knots extracted from 31×31 and 55×55 must be the same, because the materials should not depend
   on the size.
2. The frames rebuilt from the extracted knots must match Knuth's, edge for edge.
3. The program prints a **fingerprint** (FNV-1a) of the materials. `frame` prints the fingerprint of
   its own materials, including `knuthCorners`, in the same way, so if the two numbers differ, one of
   the programs has gone wrong.

If the first or second check fails, the build stops immediately. The fingerprint is especially
important, because even if `knuthCorners` is damaged, `frame` may still report "one closed
knight's tour ✓". It just isn't Knuth's, and only the fingerprint can catch that.

### Why only 7×7 has to be given as a string of moves

**It isn't for lack of material.** If the four knots are placed on a 7×7 board as they are, **70** edges
pile up on the board, while only **48** are needed. Moreover, every one of Knuth's 48 edges is among
those 70. Nothing is missing; there are 22 too many.

The reason is that the knots overlap. A knot extends 8 rows down and 7 cells across from its corner. So
along one side, the horizontal arm of one knot (7 cells) and the vertical arm of the next (8 cells) lie
in a row, occupying columns `0..6` and `N-8..N-1`.

| N | Where the two knots lie along a side | Between them |
| --- | --- | --- |
| 31 | `0..6` and `23..30` | A gap, which the modules fill |
| 13 | `0..6` and `5..12` | An overlap of 2 cells: they interlock (the limit of a sound overlap) |
| 7 | `0..6` and **`-1..6`** | The second starts off the board: they lie on top of each other |

When the knots lie on top of each other, cells get more than two edges, and the construction doesn't say
which of the 22 extra edges to remove. So 7×7 is **not a product of this construction but the base from
which it grew**: the starting point from which Knuth gets the next frame by "inserting four of the
modules." `frame` requires `n ≥ 13` for exactly the same reason.

The numbers 70 and 48 are not just claimed here; the program actually counts them.

## Files

| File | Description |
| --- | --- |
| [frames.gw](frames.gw) | The GWEB source: both the Go program and its documentation |
| [Makefile](Makefile) | Build rules |
| [frames.png](frames.png) | The picture at the top, rendered from `frames-2.pdf` by `make png` |
| [nested-wall.mp](nested-wall.mp) | The wall version in MetaPost alone, without Go: the tours come from `../deco-frame/knight-frame.mp`. The tours match `frames-2.pdf` segment for segment; only the random blotches on the wall differ |
| `decoframe.pdf` | The portrait frame used as the document's page background, built by the `frame` project |
| `frames.go`, `frames.mp`, `frames-1.pdf`, `frames.tex`, `frames.pdf` | Generated files (removed by `make clean`) |
