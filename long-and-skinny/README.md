# Long and Skinny Knight's Tours

<p align="center">
  <img src="long-and-skinny.png" width="300" alt="Long and skinny knight's tours">
</p>

These MetaPost macros redraw the **strips three cells wide** that hang in Donald E. Knuth's
[knight's tour gallery](https://cs.stanford.edu/~knuth/knights.html). Each strip is a single
closed knight's tour, and its length is a parameter.

| Macro | Board | What it is |
| --- | --- | --- |
| `lvl_eight_frz(n, vert, grid)` | 3×(10*n*+20) | The frieze above the elevator door on level 8 |
| `lvl_three_lft(n, vert, grid)` | 3×(4*n*+16) | The left strip of [KTb](https://cs.stanford.edu/~knuth/KTb.jpg) on level 3 (*n*=3 in the photo, 3×28) |
| `lvl_three_mid(n, vert, grid)` | 3×(4*n*+10) | The middle strip of KTb (*n*=4 in the photo, 3×26) |
| `lvl_three_rgt(n, vert, grid)` | 3×(8*n*+12) | The right strip of KTb (*n*=2 in the photo, 3×28) |

They are based on Chapter 42, "Long and Skinny Knight's Tours," of Knuth's book *Selected Papers
on Fun and Games*.

## Building

```sh
make          # frieze-1.pdf ... frieze-20.pdf
make png      # render figure 20 (the whole of KTb) as long-and-skinny.png (needs ImageMagick)
make clean
```

All you need is `mpost` and `mptopdf` from TeX Live. The two styles and the background and grid
macros come from `ktknot.mp` in the neighboring [celtic](../celtic/) directory, so that file has
to be in place.

There are seventeen figures. Figures 1–9 are on paper (`paperlook`) and 11–19 are on the wall
(`walllook`); figures with the same last digit show the same thing. Numbers 5, 10, and 15 are
unused.

| Last digit | Figure |
| --- | --- |
| 1–4 | The level 8 frieze with *n*=2, in the four combinations of horizontal/vertical and without/with grid |
| 6–8 | The left, middle, and right strips of level 3, upright and at the size they hang on the wall |
| 9 | The left strip of level 3, on its side and with the grid |

Figure 20 imitates the whole of photo KTb: the three strips stand exactly where they hang in the
photo, mottled wall included.

## Usage

The file `frieze.mp` is both the package and the list of figures. To produce more figures, add a
`beginfig` at the end, before `end.`.

```metapost
beginfig(21); paperlook; uu := 8;  lvl_eight_frz(5, false, false); endfig;
beginfig(22); walllook;  uu := 12; lvl_three_mid(1, true,  true);  endfig;
```

| Argument | Meaning |
| --- | --- |
| `n` | How many copies of the period to lay down; 0 or more |
| `vert` | If true, the strip is turned 90 degrees to stand upright. The three strips of KTb hang vertically, so true gives the wall version |
| `grid` | If true, the tile grid is drawn too |

The styles are those of the Celtic package: thin black lines on white for paper, and white lines
on dark tiles for the wall. Unlike the Celtic tours, these strips are drawn not as ribbons but as
**a single thin line**, whose color and width are set by `hair` and `hairw`. Call the style first
and set `uu` afterward. The wall style looks better with a somewhat larger `uu`: with 8bp cells,
the gap between tiles is only 1.4bp and the cells blur together.

## Column codes

Chapter 42 treats a 3×*N* tour as a **state machine that appends one column at a time**. For each
new column, a three-digit number *abc* records which edges enter its three cells, and the values
within each digit add up (page 514).

| Digit | `+1` | `+2` |
| --- | --- | --- |
| *a* → (0,j) | (1,j−2)—(0,j) | (2,j−1)—(0,j) |
| *b* → (1,j) | (0,j−2)—(1,j) | (2,j−2)—(1,j) |
| *c* → (2,j) | (0,j−1)—(2,j) | (1,j−2)—(2,j) |

All four strips here can be read in this code.

## The frieze above the door on level 8

In his notes on the gallery, Knuth gives the motif

> `133-122-011-023-131-110-231-223-001-101`

Decoding it by the rules above yields one period: 10 columns and 30 edges. Every cell of a closed
tour has two edges, so there are as many edges as cells, and 10×3 = 30 agrees.

The motif only fills the middle. Knuth didn't record the twenty columns at the two ends that close
the cycle, so I searched for end codes under the same rules.

| | Column codes |
| --- | --- |
| Left end | `000-201-133-122-011-023-131-311-200-202` |
| Right end | `133-122-011-023-033-111-211-002-131-333` |

These ends are not the only ones. With ten columns on each side there are **7744 possibilities**,
and all of them work for every *n*. It is hard to tell from the photo which one Knuth used, so I
picked one. Also, this strip has no symmetry other than translation (no glide reflection and no
180-degree rotation), so no tour has left and right ends that mirror each other. I checked all
7744.

The piece on the **wall to the left** of the elevator, also on level 8, is the set of nested
frames. It is three cells wide too, but the pattern is different. See [frames](../frames/).

## The three strips on level 3

The original is photo KTb: three strips hanging vertically side by side, whose edges are
transcribed here. All 246 cells have degree exactly 2, and each strip is a single cycle.

Converting the transcription back into column codes revealed the periods, which is what made it
possible to take the length as a parameter. In the middle and right strips, using a single copy of
the basic period splits the tour into two cycles depending on parity, even though every degree is
2. So I grouped two copies into one period, which is why the period is 4 columns in the middle
strip and 8 in the right one.

The three are different tours. The left and right strips have the same size, but no reflection or
rotation makes them coincide. It is pleasing that the middle one is 3×26: Knuth gives 3×(12*n*+14)
for the level 4 frieze, and *n*=1 makes that 26.

### The whole photo: figure 20

| Feature | Value |
| --- | --- |
| Wall tile | Exactly half a hanging's cell |
| Gap between a hanging's tiles | 0.085 of a cell |
| Cord | 0.0285 of a cell thick |
| A hanging's tiles | `.078white` and `.137white`, alternating like a chessboard |
| Wall background / light wall tiles | `.075white` / `.145white` |

The key to this photo is that a wall tile is half the size of a hanging's cell. That lets the three
strips hang half a cell out of step with one another. Measured in wall tiles, the strips are
exactly one tile apart, and the middle strip is inset by one hanging cell at the top and bottom.

The mottling of the wall is nothing like that of [KTg](../celtic/). There, the tiles varied
continuously, getting darker away from the hangings. Here there are only two kinds, light and
dark, and about two in three are light. So each tile is decided by a coin toss that comes up light
with probability 0.64. In the photo, two neighboring light tiles merge with no gap between them.
Each tile therefore looks at its four sides separately and draws back by the width of the gap only
where the neighbor is dark.

## Files

| File | Description |
| --- | --- |
| [frieze.mp](frieze.mp) | Macros for the four strips, and the 17 figures |
| [Makefile](Makefile) | Build rules |
| [long-and-skinny.png](long-and-skinny.png) | The picture at the top, rendered from figure 20 by `make png` |
| `frieze-*.pdf`, `frieze.[0-9]*`, `frieze.log` | Generated files (removed by `make clean`) |
