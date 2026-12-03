# Decorative Knight's Tour Frames

<p align="center">
  <img src="deco-frame.png" width="600" alt="A decorative knight's tour frame">
</p>

This program takes the frame pattern in the very last picture
([KTf](https://cs.stanford.edu/~knuth/KTf.jpg)) of Donald E. Knuth's
[knight's tour gallery](https://cs.stanford.edu/~knuth/knights.html) and **rebuilds it as a
rectangle of any size**.

The original frames are square. Here the same pattern of tightly interlocked six-pointed stars is
bent to whatever size you like, such as the tall proportions of A4 paper. And the result is not
just an ornament: it is **a genuine, single closed knight's tour that runs all the way around a
border three cells wide**.

The program is a literate program written in [GWEB](https://github.com/sjnam/gweb), so the single
file [frame.gw](frame.gw) serves as both the Go source and its documentation. **Every page** of
that document is surrounded by a frame the program built.

## Requirements

| Tool | Purpose |
| --- | --- |
| Go 1.26 or later | Runs `frame.go` |
| GWEB (`gtangle`, `gweave`) | Extracts the Go source and the TeX document from the `.gw` file |
| TeX Live (`mpost`, `mptopdf`, `luatex`) | MetaPost figures and typesetting |
| `kotexgweb` | GWEB macros for Korean |
| Noto CJK fonts | Korean typesetting |

## Building

```sh
make doc     # gtangle → go run → mpost → mptopdf → gweave → luatex
make png     # build a separate landscape frame (73×103) and render it as deco-frame.png (needs ImageMagick)
make clean   # remove generated files
```

This produces the document `frame.pdf` (23 pages) and seven figures (`frame-1.pdf` …
`frame-7.pdf`). `frame-1.pdf` is the frame, and the others are illustrations for the text.

## Usage

```sh
go run frame.go            # default 103×73 (A4 proportions, portrait)
go run frame.go 121 85     # any size you like
go run frame.go 73 103     # swap the arguments for a landscape frame
```

The arguments are the height and the width, in that order. Any rectangle works as long as each
side meets the condition below, so a landscape frame is just a matter of swapping the two numbers.
There is no need for the program to produce both, so it **builds only one frame**.

**Each side must be at least 13 and leave a remainder of 1 when divided by 6.** The star pattern
repeats every six cells, and the four corner knots take up room of their own, so otherwise the
modules don't fit the side exactly. If the condition isn't met, the program stops right there.

The lower limit is 13 because a 13×13 frame consists of **nothing but the four corner knots, with
no modules at all** (4 × 30 = 120 = 6(13+13) − 36). It is the smallest size at which the four knots
just fit without crowding each other.

Running the program creates `framedef.mp` and reports whether the frame really is a single closed
tour. That file is all it produces, because the frame is the only thing that depends on the size.

The program prints its report in Korean. In English it reads:

```text
Frame: 103×73, 1020 edges, corner arrangement 0123 (Knuth's), a single closed knight's tour ✓
Material fingerprint: 74dc9931 (must equal the one frames prints)
```

The "corner arrangement" says which knot went in each of the four corners. Knuth's own arrangement
`0123` works as is for many sizes, including the default. For the others, the program picks a
different one.

## Using the frame in other documents

What `frame.go` produces is **`framedef.mp`**, which contains only a macro definition. The driver
`frame.mp`, which reads it and draws the frame in plain black and white, is not generated; it is a
source file in this repository.

```metapost
def frame(expr line, bg, pw)
```

The macro takes the line color (`line`), the background color (`bg`), and the line width (`pw`), so
you can read `framedef.mp` and restyle the frame as you wish. The size is not an input to the
macro; it is fixed when you run `frame.go`. If you need a landscape frame, swap the arguments and
run the program again to make a new `framedef.mp`.

The file to read is **`framedef.mp`**, not `frame.mp`. `frame.mp` finishes with `end.`, which stops
MetaPost on the spot. If you `input` it, you get the default black-and-white figures and your own
`beginfig` never runs. `framedef.mp` has no `end.`, so this can't happen.

### Colors

You can pass MetaPost color names, RGB triples, and CMYK quadruples as they are. The parameters are
`expr` parameters, so any color type will do.

```metapost
input framedef;

% named colors
beginfig(1); frame(0.6red, 0.95white, 0.3pt); endfig;

% RGB: three components make an rgbcolor
beginfig(2); frame((0.2,0.35,0.75), (0.97,0.97,1.0), 0.4pt); endfig;

% CMYK: four components make a cmykcolor
beginfig(3); frame((0,0.85,0.85,0.10), (0,0,0.05,0), 0.4pt); endfig;

end.
```

Through `mptopdf`, RGB comes out as the PDF operator `rg` and CMYK as `k`, unchanged. Placed in a
CMYK document for printing, the colors are not converted to RGB.

### As a page background

To put the frame on every page of a document, redefine `\plainoutput` to add the background
picture, as the limbo part of `frame.gw` does. The index is set in two columns and doesn't go
through `\plainoutput`, so gwebmac's `\coloutput` has to be adjusted too if the index pages are to
be framed.

### MetaPost only, without Go: `knight-frame.mp`

`framedef.mp` is a generated file that holds the coordinates for one size, so changing the size
means running Go again. [knight-frame.mp](knight-frame.mp), also in this repository, is a
self-contained macro that builds the same frame **in MetaPost alone**. The size is an input to the
macro, so you don't need Go, and you can draw several sizes in one document.

```metapost
def frame(expr h, w, line, bg, pw)
```

The first two inputs are the height and the width, and the other three are the same as in
`framedef.mp`. The file has no `end.`, so you can `input` it directly.

```metapost
input knight-frame;

beginfig(1); frame(103, 73, black, white, 0.3pt); endfig;           % A4 portrait
beginfig(2); frame(73, 103, (0.2,0.35,0.75), white, 0.3pt); endfig; % landscape, RGB
beginfig(3); frame(7, 7, black, white, 0.3pt); endfig;              % the base case

end.
```

The size condition is the same as for `frame.go` (each side at least 13, with remainder 1 when
divided by 6), except that **7×7** is also accepted. A corner knot takes up eight rows, so four of
them don't fit on a 7×7 board; it is a base case outside the construction. For this size only, the
macro follows the 48 steps of Knuth's own tour.

`frame.go` finds the corner arrangement by filtering and searching, but this file looks it up in a
table. With `Nh = 6p+1` and `Nw = 6q+1`, the set of arrangements that work depends only on
(p mod 4, q mod 4), so it is enough to record the answers for sixteen residue classes. That leaves
straight-line drawing code with no filtering, no removal of duplicates, and no search. I compared
its set of line segments with that of `framedef.mp` for 169 sizes (p, q = 2…14) and found no
differences. The four facts it relies on are explained in the comments at the top of the file.

Being lighter, it gives up two things.

- It doesn't do the checks that `frame.go` does (whether there is only one cycle, and the material
  fingerprint). The principles and the checks are in `frame.gw`; this file uses the results.
- MetaPost's numbers are limited to 4096, so the coordinates overflow when a side exceeds about
  1365 cells. `frame.go` has no such limit.

Both files define a macro named `frame`, so don't read both into one document.

## How it works

1. The edges were read off Knuth's picture. The module of period 6 along the straight sides has
   eighteen edges (`knuthMod`), and the knot that turns a corner has thirty. These are the
   materials. The two numbers have different causes. **Geometry determines the 18**: if every
   degree is 2, there are as many edges as cells, and one period has 6×3 = 18 cells. **Arithmetic
   forces the 30**: with `Nh = 6p+1` and `Nw = 6q+1` there are `2(p+q)-8` modules, so
   `18[2(p+q)-8] + 4C = 6(Nh+Nw)-36` gives `C = 30`. The variables `p` and `q` cancel, which means
   that 30 is a constant independent of the size, and that is why a single table of knots can
   build every size. The derivations are in §5 and §11 of `frame.gw`.
2. There are **four** corner knots (`knuthCorners`). They are what remains of Knuth's 55×55 tour
   after the modules are removed, divided among the four corners, and they are identical to the
   ones obtained from 31×31. The crucial point is that the four are not all the same. There are
   **three kinds**: knot 0 is the basic form, knots 1 and 2 differ from it in five edges, and
   knot 3 differs in two.
3. Modules are laid along the four sides, one every six cells, and the knots are placed in the four
   corners. The differences between the knots are exactly the **jumps** that connect the cycles, so
   putting each knot in its place is enough to thread four cycles into one. No repair such as 2-opt
   is needed, and none can be allowed. If one knot is rotated into all four corners, all 1020 cells
   still have degree 2, but the edges split into four cycles (106, 404, 404, 106). At 103×73 there
   are only twelve 2-opt moves that join different cycles, and all of them lie within six cells of
   a corner. So any use of 2-opt necessarily makes the corners differ from Knuth's. This is
   explained, with a figure, in §28 of `frame.gw`.
4. To decide which knot goes in which corner, the program tries arrangements, starting with Knuth's
   `0123`, and uses the first that gives a single closed tour. There are 4⁴ = 256 arrangements, and
   for every size tested at least one of them worked.
5. When the frame is finished, the program walks along it (`loopID`) to check that there is only
   one cycle and that the number of edges is `6(Nh+Nw)-36`. Since every cell has degree 2, this is
   also the number of cells in the border.

At the same size, **Knuth's own frame is reproduced exactly.** The 55×55 frame agrees with his
55×55 tour, edge for edge.

The neighboring [frames](../frames/) keeps watch over whether these materials are really those of
his picture. That program removes the modules from Knuth's tours to **extract the corner knots by
itself**, then computes a fingerprint in the same way. If the two numbers differ, one of the
programs has gone wrong. Even if `knuthCorners` is damaged, this program may still report "a single
closed tour ✓" (just not Knuth's), so the fingerprint is the only guard.

## Files

| File | Description |
| --- | --- |
| [frame.gw](frame.gw) | The GWEB source: both the Go program and its documentation |
| [Makefile](Makefile) | Build rules |
| [deco-frame.png](deco-frame.png) | The picture at the top. `make png` builds a separate landscape frame (73×103) and renders it |
| [frame.mp](frame.mp) | Handwritten MetaPost source that draws all seven figures used in the document |
| [knight-frame.mp](knight-frame.mp) | Self-contained macro that takes the size as input and builds the frame in MetaPost alone. Use it without Go |
| `framedef.mp` | Generated. Defines the frame macro; this is the file other documents read |
| `frame.go`, `frame-[1-7].pdf`, `frame.tex`, `frame.pdf` | Generated files (removed by `make clean`) |
