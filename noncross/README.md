# Noncrossing Knight's Cycles

<p align="center">
  <img src="noncross.png" width="600" alt="A noncrossing knight's cycle">
</p>

These MetaPost macros redraw the three pictures that hang on level 4 of Donald E. Knuth's
[knight's tour gallery](https://cs.stanford.edu/~knuth/knights.html). The knight's path never
crosses itself in any of them.

| | Picture | What it is |
| --- | --- | --- |
| `showcycle(n, grid)` | [KTc](https://cs.stanford.edu/~knuth/KTc.jpg) | A single noncrossing cycle on a 58×58 board |
| `showsmall(k, grid)` | [KTd](https://cs.stanford.edu/~knuth/KTd.jpg) | Optimal cycles for eight boards, 3×10 … 10×10 |
| `showmodules(m, k, grid)` | [KTe](https://cs.stanford.edu/~knuth/KTe.jpg) | A small noncrossing cycle of length fourteen, repeated |

`showallsmall(grid)` stacks the eight cycles of KTd vertically, as in the photo.

## One big cycle: KTc

This is a closed knight's cycle on a 58×58 board that never crosses its own path. Such a cycle can't
cover the whole board; the one in the photo covers **2982** of the 3364 cells. It is the work of Robin
Merson, and the full story is in Chapter 40 of *Selected Papers on Fun and Games*.

Here I worked out how the cycle is put together, so the macro builds not just 58 but **every size in the
sequence 18, 26, 34, …**. At 58 it reproduces Knuth's picture, edge for edge.

## Building

```sh
make          # noncross-1.pdf ... noncross-17.pdf
make png      # render figure 1 as noncross.png (needs ImageMagick)
make clean
```

All you need is `mpost` and `mptopdf` from TeX Live. The two styles and the background and grid macros
come from `ktknot.mp` in the neighboring [celtic](../celtic/) directory, so that file has to be in place.

## Usage

```metapost
input noncross;

beginfig(1); walllook;  uu := 9; hairw := .8pt; showcycle(58, true);  endfig;
beginfig(2); paperlook; uu := 6; hairw := .3pt; showcycle(58, false); endfig;
beginfig(6); walllook;  uu := 9; hairw := .8pt; showmodules(11, 3, true); endfig;
beginfig(9); walllook;  uu := 9; hairw := .8pt; showallsmall(true);       endfig;
```

In `showcycle(n, grid)`, `n` is the size of the board. In `showmodules(m, k, grid)`, `m` and `k` are the
numbers of copies of the pattern down and across. In `showsmall(k, grid)`, `k` selects one of the small
boards (1 is 3×10 and 8 is 10×10). If `grid` is true, the tile grid is drawn too. `uu` is the size of a
cell and `hairw` is the line width. There are two styles: `paperlook` (thin black lines on white paper)
and `walllook` (white cord on dark tiles).

**`n` must be at least 18 and leave a remainder of 2 when divided by 8.** That means 18, 26, 34, 42, 50,
58, 66, 74, …. The border pattern repeats every eight cells, and the finishing pieces at both ends take
up room of their own. The number of cells covered is

$$n^2 - 7n + 24$$

For `n = 58` this is 2982, which agrees with the number Knuth gives.

## How it works

### The interior takes one line

Once I had transcribed the cycle, its interior turned out to be surprisingly simple. It is invariant under
the translations `(1,1)` and `(1,-1)`. The lattice they generate splits the board into two classes by
parity, so a cell's local configuration can take only two forms, depending on the parity of `r+c`. I
counted, and that is indeed the case. The whole rule is this:

> Connect every cell with `r+c` even to `(r+1, c+2)` and to `(r+2, c+1)`.

Odd cells connect the opposite way, which is just the same edges seen from the other end. If this rule is
applied to the whole board, the interior doesn't differ from Knuth's picture at all.

It is fun to trace what the rule produces. From an even cell you go by `(1,2)`, then by `(-2,-1)`, then by
`(1,2)` again, and so on, advancing by `(-1,1)` in each period like the teeth of a saw. The result is a
zigzag band that marches up and to the right along an antidiagonal, and that is the pattern that catches
the eye in the photo. Each band occupies the two antidiagonals `r+c = s` and `s+3`, and there is one band
for every even `s`. The rule has nothing to do with the size, so it applies unchanged for any `n`.

### The border is the hard part

On an infinite board the bands would go on forever, but the board is finite, so each band has to be finished
off at both ends, and those finishes have to thread all the bands into a single cycle without any crossings.
That is where Merson's ingenuity lies. All the edges that depart from the rule lie within the **four outermost
layers** of the board: the 386 edges removed from the rule and the 176 edges added to it are all in that
margin, and inside it, in rows and columns 4–53, not a single edge differs from the rule.

Measuring the departures along each side showed **a period of eight cells**, with only a few cells at each end
that fall outside the period. The lengths of these finishing pieces **differ from side to side.**

| Side | Leading finish | Trailing finish |
| --- | --- | --- |
| Top | 4 cells | 4 cells |
| Bottom | 4 cells | 5 cells |
| Left | 4 cells | 2 cells |
| Right | 7 cells | 2 cells |

This asymmetry was unexpected. When I used the top side's 4/4 on all four sides, even 58 wasn't reproduced; I
got 2980 instead. In fact, **only the interior** of this cycle is symmetric under reflection in the main
diagonal. The interior rule is invariant because the reflection merely exchanges `(1,2)` and `(2,1)`, but the
finishes on the top and left sides are definitely different. The other dihedral transformations already fail
in the interior.

This opens the way to other sizes. Treat a side as a leading finish, several copies of the period, and a
trailing finish, and then vary the number of periods. The period is eight, so `n` must leave a remainder of 2
when divided by 8 for everything to fit, and it must be at least 18 to keep the two finishes from overlapping.

## Checks

I checked the transcribed cycle again from scratch.

1. All 2982 edges are knight's moves and lie on the board.
2. All 2982 cells have degree 2, and walking along the path gives a length of 2982, so there is only one cycle.
3. **No two edges cross.** This is the very definition of this level.
4. Deep in the interior, no edge departs from the rule.

The final confirmation is that 2982 is the number Knuth gives.

After generalizing the size, I built the twelve sizes from 18 to 106 and tested them against checks 2 and 3.
Every one was a single noncrossing cycle. Sizes that don't leave a remainder of 2 when divided by 8 (52, 54, 56,
60, 62, 64) all have broken degrees and are rejected. The line segments of the figure built at 58 are also
exactly those of the cycle I first transcribed.

## Eight small boards: KTd

Beside the elevator, eight small hangings are lined up vertically. From top to bottom they are 3×10, 4×10, …,
10×10, and each shows the longest noncrossing cycle on its board. Knuth notes that Thomas Rayner Dawson and
Wolfgang Pauly found the optimal cycle of this kind for 8×8 in 1931, and that its optimality was confirmed by
machine only in 1968.

The numbers of edges are as follows.

| Board | 3×10 | 4×10 | 5×10 | 6×10 | 7×10 | 8×10 | 9×10 | 10×10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Edges | 10 | 16 | 22 | 28 | 36 | 42 | 50 | 54 |

In all eight, every degree is 2, there is a single cycle, and no two edges cross. A knight changes cell color at
every move, so the length of a closed cycle is always even.

## A repeating pattern: KTe

Level 4 has one more hanging, a tall one. This is **not** one big cycle. Look closely and you find
**thirty-three small cycles of length fourteen** on a 61×14 board, all of them translations of the same pattern.
They are placed on a grid with a spacing of five cells vertically and four horizontally.

One copy of the pattern is a closed knight's cycle through fourteen cells that doesn't cross its own path. It is
six cells wide but **eleven cells** tall, much more than the vertical spacing of five, so neighboring copies reach
deep into each other's territory. The trick of this pattern is that no two edges cross even so: the knight wanders
outside its own box without touching the boxes next door. Knuth describes this approach as repeating a module.

All 462 edges form cycles in which every degree is 2, and no two edges cross.

`showmodules(m, k, grid)` lays down `m` copies of the pattern vertically and `k` horizontally. The board is then
`(5m+6) × (4k+2)`, because the pattern is eleven cells tall and six wide and the spacings are five and four. The
hanging in the photo has `m = 11` and `k = 3`.

## Files

| File | Description |
| --- | --- |
| [noncross.mp](noncross.mp) | The MetaPost source. The interior rule is a loop; the border is a table with 633 entries |
| [Makefile](Makefile) | Build rules |
| [noncross.png](noncross.png) | The picture at the top, rendered from figure 1 by `make png` |
| `noncross-[1-9].pdf`, `noncross-1[0-7].pdf` | Generated files (removed by `make clean`) |

There are seventeen figures.

| Number | What it shows |
| --- | --- |
| 1 | 58, exactly as in KTc (wall style with grid) |
| 2 | 58 as it would appear in a book |
| 3, 4, 5 | 26, 18, and 90, built by the same construction |
| 6 | The repeating pattern of KTe, exactly as in the photo |
| 7 | A single copy of the pattern, enlarged |
| 8 | The pattern spread out horizontally, to show how the copies interlock |
| 9 | The eight cycles of KTd, lined up as in the photo |
| 10–17 | Those eight, one at a time (3×10 to 10×10) |
