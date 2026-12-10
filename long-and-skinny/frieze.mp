% frieze.mp -- the bands three cells wide in Knuth's knight's tour gallery.
%
% Two sets are here. All are three cells wide, each is a single closed knight's
% tour, and each takes its length as a parameter.
%
%   lvl_eight_frz (n, vert, grid)   3x(10n+20)   frieze above the 8th-floor elevator
%   lvl_three_lft (n, vert, grid)   3x(4n+16)    left band of KTb.jpg   (photo: n=3)
%   lvl_three_mid (n, vert, grid)   3x(4n+10)    middle band of KTb.jpg (photo: n=4)
%   lvl_three_rgt (n, vert, grid)   3x(8n+12)    right band of KTb.jpg  (photo: n=2)
%
% All four take the same arguments.
%   n     How many periods. 0 or more.
%   vert  If true, stand it upright. All four are drawn lying horizontally, so
%         true turns them 90 degrees. The three bands of KTb.jpg hang upright on
%         the wall, so true is the wall look.
%   grid  If true, lay the grid and cells underneath.
%
% The background and line colors borrow the two looks from ../celtic/ktknot.mp
% next door. paperlook gives thin black lines on white; walllook gives thick
% white lines on dark tiles, like the wall in Knuth's photo. Each figure picks
% one inside its beginfig.
%
% To build:  mptopdf frieze.mp   -> frieze.1 ... (EPS),  frieze-1.pdf ... (PDF)
% There are no TeX labels, so it doesn't matter which TeX mptopdf has mpost use.
%
% ============================================================================
% The frieze above the 8th-floor door (lvl_eight_frz)
% ============================================================================
% On the same 8th floor, the one on the {\it left wall\/} of the elevator is the
% nested frames, a different pattern from this one. It too is three cells wide,
% so don't confuse them.
%
% The pattern comes from the motif `133-122-011-023-131-110-231-223-001-101'
% that Knuth wrote down, decoded by the rules in Chapter 42, "Long and Skinny
% Knight's Tours" (p.514), of his book Selected Papers on Fun and Games. The
% rules view a 3xN tour as a state machine that adds one column at a time---
% each new column is described by a three-digit number abc telling which edges
% come into its three cells, with values adding up digit by digit:
%
%   a: +1 is (1,j-2)-(0,j),  +2 is (2,j-1)-(0,j)
%   b: +1 is (0,j-2)-(1,j),  +2 is (2,j-2)-(1,j)
%   c: +1 is (0,j-1)-(2,j),  +2 is (1,j-2)-(2,j)
%
% The motif only fills the middle; Knuth didn't record the twenty columns at
% the two ends that close the cycle. So I found end codes by search under the
% same rules. The left column codes are
% `000-201-133-122-011-023-131-311-200-202', and the right ones
% `133-122-011-023-033-111-211-002-131-333'.
%
% These are not the only ends. Cut at ten columns on each side, there are 7744,
% and every one works for all n. The photo alone can't tell which one Knuth
% used, so I picked one of them. Also, this band has no symmetry other than
% translation (no glide reflection, no 180-degree rotation), so no tour exists
% whose left and right ends mirror each other---I checked all 7744.
%
% ============================================================================
% The three bands on the 3rd floor (lvl_three_lft, lvl_three_mid, lvl_three_rgt)
% ============================================================================
% The source is Knuth's photo.  https://cs.stanford.edu/~knuth/KTb.jpg
% Three bands hang upright side by side on a wall, and the edges written here
% are copied from them. All 246 cells have degree exactly 2, and each band is a
% single cycle.
%
% Translating the transcription back into Knuth's column codes revealed the
% periods, so the length could become a parameter. For the middle and right
% bands, a single copy of the period splits the cycle in two depending on parity
% (even though every degree is 2), so two copies are bundled into one period.
% That is why the middle band's period is 4 columns and the right band's 8.
%
% The three are different tours. The left and right ones are the same size, yet
% no reflection or rotation makes them coincide. It is pleasing that the middle
% one is 3x26---26 is n=1 of the 3x(12n+14) that Knuth wrote down.
%
% Figure 20 at the very end sets these three up just as in the photo, wall and
% all. How it imitates the look and the blotches on the wall is written there.

% The background is borrowed as is from the Celtic knot package. Cells are laid
% and line colors set as paperlook and walllook dictate, so these bands keep
% house with the hangings next door. Only five things are borrowed---the two
% looks, setboard to fix the board, and backdrop and gridboard to lay the
% background. The knot-weaving part is left alone, because these bands are
% drawn not as ribbons but as single thin lines.
input ../celtic/ktknot;

paperlook;             % default; each figure picks again in its beginfig.
uu := 8;               % the size of one cell

% One edge. The first index runs across (0..2), the second along the length.
% Rows grow downward, so y is flipped. Drawn as is, the band therefore lies
% horizontally. The reckoning is the same as K on the Celtic side, so the
% board's position matches the one setboard sets.
def e(expr ra, ca, rb, cb) =
  draw (ca*uu, -ra*uu)--(cb*uu, -rb*uu);
enddef;

% The pen for the pattern, set by the look---thin black lines on paper, thick
% white lines on the wall.
def cordpen = drawoptions(withpen pencircle scaled hairw withcolor hair); enddef;

% Place one band figure according to the parameters. All four share it.
%   pp    the pattern picture (lying horizontally)
%   len   the board's length; the grid is made to fit it.
%   vert  if true, turn it 90 degrees to stand upright.
%   grid  if true, lay the grid underneath.
% The trick is to combine grid and pattern into one picture and then rotate it.
% Drawn separately and then rotated, the grid alone would stay in place.
%
% The background band (backdrop) is always laid, even without the grid. In the
% wall look the pattern is white lines, so without a background it would be
% white lines on white paper and nothing would show. In the paper look the
% background is white, so laying it makes no difference.
def showband(expr pp, len, vert, grid) =
  begingroup
    save qq; picture qq;
    drawoptions();   % turn off the pen left on from the pattern,
                     % or it would paint over the background.
    qq := image(
      setboard(len, 3);
      backdrop(brim);
      if grid: gridboard; fi
      draw pp;
    );
    draw if vert: qq rotated 90 else: qq fi;
    drawoptions();
  endgroup
enddef;

% ===== The frieze above the 8th-floor door ==================================

% The thirty edges one period adds. The period is ten columns, and a closed tour
% has two edges at each cell, so there are as many edges as cells: 10*3 = 30.
% Columns 0..9 are its own; edges sticking out into columns 10 and 11 meet up in
% the next period.
% Names must not end in digits---MetaPost reads them as array subscripts.
def period =
  e(0,0, 1,2); e(0,1, 2,2); e(1,1, 2,3);
  e(0,2, 2,3); e(0,2, 1,4); e(0,3, 2,4);
  e(0,3, 1,5); e(1,3, 2,1); e(0,4, 1,2);
  e(0,4, 1,6); e(1,4, 2,2); e(0,5, 1,3);
  e(0,5, 2,6); e(1,5, 2,7); e(0,6, 2,5);
  e(0,6, 2,7); e(1,6, 2,4); e(0,7, 2,6);
  e(0,7, 2,8); e(1,7, 2,5); e(0,8, 2,9);
  e(0,8, 1,10); e(1,8, 2,10); e(0,9, 1,7);
  e(0,9, 2,10); e(1,9, 2,11); e(0,10, 1,8);
  e(1,10, 2,8); e(0,11, 1,9); e(1,11, 2,9);
enddef;

% The left end, thirty-four edges. It uses columns 0..11, and the last two mesh
% with the first period.
def capleft =
  e(0,0, 2,1); e(0,0, 1,2); e(1,0, 2,2);
  e(1,0, 0,2); e(2,0, 0,1); e(2,0, 1,2);
  e(0,1, 2,2); e(1,1, 2,3); e(1,1, 0,3);
  e(2,1, 1,3); e(0,2, 1,4); e(0,3, 2,4);
  e(1,3, 2,5); e(2,3, 1,5); e(0,4, 2,5);
  e(0,4, 1,6); e(1,4, 0,6); e(2,4, 1,6);
  e(0,5, 2,6); e(0,5, 1,7); e(1,5, 0,7);
  e(0,6, 2,7); e(2,6, 0,7); e(1,7, 2,9);
  e(2,7, 0,8); e(0,8, 1,10); e(1,8, 0,10);
  e(1,8, 2,10); e(2,8, 1,10); e(2,8, 0,9);
  e(0,9, 2,10); e(1,9, 0,11); e(1,9, 2,11);
  e(2,9, 1,11);
enddef;

% The right end, twenty-six edges, written with the end of the last period as
% origin.
def capright =
  e(0,10, 1,12); e(0,11, 2,12); e(1,11, 2,13);
  e(2,11, 1,13); e(0,12, 2,13); e(0,12, 1,14);
  e(1,12, 2,14); e(2,12, 1,14); e(0,13, 2,14);
  e(0,13, 1,15); e(1,13, 0,15); e(0,14, 1,16);
  e(0,14, 2,15); e(0,15, 2,16); e(1,15, 2,17);
  e(2,15, 0,16); e(0,16, 1,18); e(1,16, 0,18);
  e(2,16, 1,18); e(0,17, 1,19); e(0,17, 2,18);
  e(1,17, 0,19); e(1,17, 2,19); e(2,17, 1,19);
  e(0,18, 2,19); e(2,18, 0,19);
enddef;

% A frieze of n periods. The board is 3x(10n+20), with 30n+60 = 3(10n+20) edges.
vardef lvl_eight_frzpic(expr n) =
  save fz; picture fz;
  cordpen;
  fz := image(period);
  image(
    capleft;
    for t = 0 upto n-1: draw fz shifted ((10 + 10t)*uu, 0); endfor
    draw image(capright) shifted (10n*uu, 0);
  )
enddef;

def lvl_eight_frz(expr n, vert, grid) = showband(lvl_eight_frzpic(n), 10n+20, vert, grid); enddef;

% ===== The three bands of KTb.jpg ===========================================

% ----- The left band --- 3x(4n+16), 12n+48 edges.
% The one on the wall is n=3, that is, 3x28.

% The front end. Columns 0..7 are its own, and the back meshes with the first
% period.
def leftcap =
  e(0,0, 1,2); e(0,0, 2,1); e(0,1, 1,3);
  e(0,1, 2,0); e(0,2, 1,0); e(0,2, 2,1);
  e(0,3, 1,1); e(0,3, 2,2); e(0,4, 1,6);
  e(0,4, 2,5); e(0,5, 1,3); e(0,5, 2,4);
  e(0,6, 1,4); e(0,6, 2,7); e(0,7, 2,6);
  e(1,0, 2,2); e(1,1, 2,3); e(1,2, 2,0);
  e(1,4, 2,6); e(1,5, 2,3); e(1,5, 2,7);
  e(1,6, 2,4); e(1,7, 2,5);
enddef;

% A period of 4 columns, 12 edges (= 4*3; here too E=V).
def leftper =
  e(0,-1, 1,1); e(0,0, 1,2); e(0,0, 2,1);
  e(0,1, 1,-1); e(0,1, 2,0); e(0,2, 1,0);
  e(0,2, 2,3); e(0,3, 2,2); e(1,0, 2,2);
  e(1,1, 2,3); e(1,2, 2,0); e(1,3, 2,1);
enddef;

% The back end, written with the end of the last period as origin.
def leftend =
  e(0,-1, 1,1); e(0,0, 1,2); e(0,0, 2,1);
  e(0,1, 1,-1); e(0,1, 2,0); e(0,2, 1,0);
  e(0,2, 2,3); e(0,3, 1,1); e(0,3, 2,4);
  e(0,4, 1,6); e(0,4, 2,3); e(0,5, 1,3);
  e(0,5, 1,7); e(0,6, 2,5); e(0,6, 2,7);
  e(0,7, 1,5); e(0,7, 2,6); e(1,0, 2,2);
  e(1,2, 2,0); e(1,3, 2,1); e(1,4, 2,2);
  e(1,4, 2,6); e(1,5, 2,7); e(1,6, 2,4);
  e(1,7, 2,5);
enddef;

vardef leftpic(expr n) =
  save pp; picture pp;
  cordpen; pp := image(leftper);
  image(
    leftcap;
    for t = 0 upto n-1: draw pp shifted ((8 + 4t)*uu, 0); endfor
    draw image(leftend) shifted ((8 + 4n)*uu, 0);
  )
enddef;

def lvl_three_lft(expr n, vert, grid) = showband(leftpic(n), 4n+16, vert, grid); enddef;

% ----- The middle band --- 3x(4n+10), 12n+30 edges.
% The one on the wall is n=4, that is, 3x26.

% The front end. Columns 0..5 are its own, and the back meshes with the first
% period.
def midcap =
  e(0,0, 1,2); e(0,0, 2,1); e(0,1, 1,3);
  e(0,1, 2,0); e(0,2, 1,0); e(0,2, 2,1);
  e(0,3, 1,1); e(0,3, 1,5); e(0,4, 2,3);
  e(0,4, 2,5); e(0,5, 1,3); e(0,5, 2,4);
  e(1,0, 2,2); e(1,1, 2,3); e(1,2, 2,0);
  e(1,4, 2,2);
enddef;

% A period of 4 columns, 12 edges (= 4*3; here too E=V).
def midper =
  e(0,0, 1,-2); e(0,0, 2,1); e(0,1, 1,-1);
  e(0,1, 2,0); e(0,2, 1,0); e(0,2, 2,3);
  e(0,3, 1,1); e(0,3, 2,2); e(1,0, 2,-2);
  e(1,1, 2,-1); e(1,2, 2,0); e(1,3, 2,1);
enddef;

% The back end, written with the end of the last period as origin.
def midend =
  e(0,0, 1,2); e(0,0, 2,-1); e(0,1, 1,-1);
  e(0,1, 1,3); e(0,2, 2,1); e(0,2, 2,3);
  e(0,3, 1,1); e(0,3, 2,2); e(1,-2, 2,0);
  e(1,0, 2,-2); e(1,0, 2,2); e(1,1, 2,3);
  e(1,2, 2,0); e(1,3, 2,1);
enddef;

vardef midpic(expr n) =
  save pp; picture pp;
  cordpen; pp := image(midper);
  image(
    midcap;
    for t = 0 upto n-1: draw pp shifted ((6 + 4t)*uu, 0); endfor
    draw image(midend) shifted ((6 + 4n)*uu, 0);
  )
enddef;

def lvl_three_mid(expr n, vert, grid) = showband(midpic(n), 4n+10, vert, grid); enddef;

% ----- The right band --- 3x(8n+12), 24n+36 edges.
% The one on the wall is n=2, that is, 3x28.

% The front end. Columns 0..8 are its own, and the back meshes with the first
% period.
def rightcap =
  e(0,0, 1,2); e(0,0, 2,1); e(0,1, 1,3);
  e(0,1, 2,0); e(0,2, 1,0); e(0,2, 2,1);
  e(0,3, 1,1); e(0,3, 2,4); e(0,4, 2,3);
  e(0,4, 2,5); e(0,5, 1,3); e(0,5, 1,7);
  e(0,6, 1,8); e(0,6, 2,5); e(0,7, 1,5);
  e(0,7, 2,6); e(0,8, 2,7); e(1,0, 2,2);
  e(1,1, 2,3); e(1,2, 2,0); e(1,4, 2,2);
  e(1,4, 2,6); e(1,5, 2,7); e(1,6, 2,4);
  e(1,6, 2,8);
enddef;

% A period of 8 columns, 24 edges (= 8*3; here too E=V).
def rightper =
  e(0,-1, 2,0); e(0,0, 1,-2); e(0,0, 1,2);
  e(0,1, 1,3); e(0,1, 2,0); e(0,2, 1,0);
  e(0,2, 2,1); e(0,3, 2,2); e(0,3, 2,4);
  e(0,4, 1,2); e(0,4, 1,6); e(0,5, 1,7);
  e(0,5, 2,4); e(0,6, 1,4); e(0,6, 2,5);
  e(0,7, 2,6); e(1,-1, 2,1); e(1,0, 2,2);
  e(1,1, 2,-1); e(1,1, 2,3); e(1,3, 2,5);
  e(1,4, 2,6); e(1,5, 2,3); e(1,5, 2,7);
enddef;

% The back end, written with the end of the last period as origin.
def rightend =
  e(0,-1, 1,1); e(0,0, 1,-2); e(0,0, 1,2);
  e(0,1, 2,0); e(0,1, 2,2); e(0,2, 1,0);
  e(0,2, 2,1); e(1,-1, 2,1); e(1,0, 2,2);
  e(1,1, 2,-1); e(1,2, 2,0);
enddef;

vardef rightpic(expr n) =
  save pp; picture pp;
  cordpen; pp := image(rightper);
  image(
    rightcap;
    for t = 0 upto n-1: draw pp shifted ((9 + 8t)*uu, 0); endfor
    draw image(rightend) shifted ((9 + 8n)*uu, 0);
  )
enddef;

def lvl_three_rgt(expr n, vert, grid) = showband(rightpic(n), 8n+12, vert, grid); enddef;

% The nine figures are produced in both looks. 1-9 are paper and 11-19 wall,
% with matching last digits---1 and 11 are the same figure, as are 9 and 19.
% The wall versions use a slightly larger uu: with 8bp cells the gap between
% tiles is only 1.4bp and the cells look smudged. After them comes one more,
% figure 20, imitating the whole photo KTb.jpg.
%
% Call the look first and set uu afterwards. The look doesn't touch uu, but it
% does reset brim, so to adjust the margin band, put that after the look too.

% ----- Paper -----
% The 8th-floor frieze --- four combinations.
beginfig(1); paperlook; uu := 8; lvl_eight_frz(2, false, false); endfig;
beginfig(2); paperlook; uu := 8; lvl_eight_frz(2, true,  false); endfig;
beginfig(3); paperlook; uu := 8; lvl_eight_frz(2, false, true ); endfig;
beginfig(4); paperlook; uu := 8; lvl_eight_frz(2, true,  true ); endfig;

% The three bands of the 3rd floor --- at the sizes on the wall.
beginfig(6); paperlook; uu := 8; lvl_three_lft(3, true, false); endfig;
beginfig(7); paperlook; uu := 8; lvl_three_mid(4, true, false); endfig;
beginfig(8); paperlook; uu := 8; lvl_three_rgt(2, true, false); endfig;
beginfig(9); paperlook; uu := 8; lvl_three_lft(3, false, true); endfig;

% ----- Wall -----
beginfig(11); walllook; uu := 12; lvl_eight_frz(2, false, false); endfig;
beginfig(12); walllook; uu := 12; lvl_eight_frz(2, true,  false); endfig;
beginfig(13); walllook; uu := 12; lvl_eight_frz(2, false, true ); endfig;
beginfig(14); walllook; uu := 12; lvl_eight_frz(2, true,  true ); endfig;

beginfig(16); walllook; uu := 12; lvl_three_lft(3, true, false); endfig;
beginfig(17); walllook; uu := 12; lvl_three_mid(4, true, false); endfig;
beginfig(18); walllook; uu := 12; lvl_three_rgt(2, true, false); endfig;
beginfig(19); walllook; uu := 12; lvl_three_lft(3, false, true); endfig;

% ============================================================================
% The whole photo --- KTb.jpg
% ============================================================================
% allthree above just stands the three bands side by side, with room to spare.
% Here we imitate the whole photo https://cs.stanford.edu/~knuth/KTb.jpg,
% following the photo both in where they hang and in the wall itself. The look
% is set up like this.
%
%   one wall tile         exactly half a hanging cell
%   gap between tiles     0.085 of a cell
%   tile outline          0.019 of a cell, .26white
%   tile corners          square (in KTg.jpg they were round)
%   cord                  0.0285 of a cell
%   hanging tiles         alternating .078white and .137white, like a chessboard
%   wall background       .075white
%   light wall tiles      .145white
%
% That a wall tile is half a hanging cell is the key to this photo. It lets the
% three bands hang offset from one another by half a cell. Counted in wall
% cells, the left band takes columns 0-5, the middle 7-12 and the right 14-19,
% exactly one wall cell apart. Vertically the left and right take rows 0-55 (28
% hanging cells) and the middle 2-53 (26 hanging cells), so the middle is set in
% by one hanging cell at top and bottom.
%
% The blotches on the wall are nothing like those of KTg.jpg. There they formed
% a continuous distribution, darker farther from the hangings; here there are
% just two kinds, light and dark, and about two in three are light. So we toss a
% coin for each cell with probability 0.64 of light. There is no clear sign of
% 2x2 clumping either, so the grouping from KTg was not brought in.
%
% But in the photo two neighboring light cells merge into one blob with no gap.
% So each tile looks at its four sides separately and pulls back by the gap only
% on the sides where the neighbor is dark.

numeric wallcols; wallcols := 20;   % size of the wall (in wall cells)
numeric wallrows; wallrows := 56;
numeric wcell;                      % one wall tile: half a hanging cell.
numeric wseam;  wseam := .32;       % gap between wall tiles (in wall cells)
numeric lite;   lite  := .64;       % probability of a light wall tile
color wtile;    wtile := .145white;

% Is the cell light? The indices are shifted by two---cells -1..wallcols are
% drawn, and asking about neighbors needs one more layer outside them. The coin
% is tossed for the outer layer too. It isn't drawn, but it decides whether the
% edge cells continue outward. The wall in the photo continues past the photo,
% so that is right.
boolean wl[][];
def scatter =
  for i = 0 upto wallcols+3: for j = 0 upto wallrows+3:
    wl[i][j] := (uniformdeviate 1 < lite);
  endfor endfor
enddef;

% One light wall tile. Unlike the tiles on a hanging it has no light
% outline---that is how the photo looks.
def wspot(expr i, j) =
  begingroup save a, b, c, e; numeric a, b, c, e;
    a := (i - .5)*wcell; b := (i + .5)*wcell;
    c := (-j - .5)*wcell; e := (-j + .5)*wcell;
    if not wl[i+1][j+2]: a := a + .5wseam*wcell; fi
    if not wl[i+3][j+2]: b := b - .5wseam*wcell; fi
    if not wl[i+2][j+3]: c := c + .5wseam*wcell; fi
    if not wl[i+2][j+1]: e := e - .5wseam*wcell; fi
    fill (a,c) -- (b,c) -- (b,e) -- (a,e) -- cycle withcolor wtile;
  endgroup
enddef;

% Record the wall cells the hangings occupy, so the blotches skip them. There are
% gaps between hanging tiles, so if the blotches were scattered first and then
% covered, they would show through the gaps.
numeric np; np := 0;
numeric px[], py[], qx[], qy[];
def claim(expr X, Y, nc, nr) =
  px[np] := X; py[np] := Y; qx[np] := X + nc - 1; qy[np] := Y + nr - 1;
  np := np + 1;
enddef;
vardef covered(expr x, y) =
  save k, b; numeric k; boolean b; b := false;
  for k = 0 upto np-1:
    if (x >= px[k]) and (x <= qx[k]) and (y >= py[k]) and (y <= qy[k]):
      b := true;
    fi
  endfor
  b
enddef;

% Hang one band with wall cell (X,Y) as its upper left. Unlike showband it lays
% no background---the wall lays the background just once, as a whole. Standing
% upright, the figure takes wall cells -1..5 in x and -1..(2len-1) in y, so
% moving it by that much puts it in place.
def hangband(expr pp, len, X, Y) =
  begingroup
    save qq; picture qq;
    drawoptions();
    qq := image(setboard(len, 3); gridboard; draw pp;);
    draw (qq rotated 90) shifted ((X + .5)*wcell, -(Y + 2len - 1.5)*wcell);
    drawoptions();
  endgroup
enddef;

% The drawing order is wall background, blotches, then the three bands.
% randomseed is fixed so that redrawing gives the same pattern. The margin is one
% wall cell all around---the photo is cut at about half a cell, but at half a
% cell the edge tiles get cut off and look untidy.
beginfig(20);
  walllook; drawoptions();
  uu := 24bp; wcell := .5uu;
  seam := .085; bevel := 0; rim := .019uu; mesh := .26white;
  tilea := .078white; tileb := .137white;
  hairw := .0285uu;
  randomseed := 3184;

  np := 0;
  claim(0, 0, 6, 56); claim(7, 2, 6, 52); claim(14, 0, 6, 56);

  fill (-1.5wcell, 1.5wcell) -- ((wallcols + .5)*wcell, 1.5wcell)
    -- ((wallcols + .5)*wcell, -(wallrows + .5)*wcell)
    -- (-1.5wcell, -(wallrows + .5)*wcell) -- cycle withcolor slab;

  scatter;
  for i = -1 upto wallcols: for j = -1 upto wallrows:
    if wl[i+2][j+2] and not covered(i,j): wspot(i, j); fi
  endfor endfor

  hangband(leftpic(3),  28,  0, 0);
  hangband(midpic(4),   26,  7, 2);
  hangband(rightpic(2), 28, 14, 0);
endfig;

end.
