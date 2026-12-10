% knight-frame.mp -- a self-contained macro that draws Knuth's star-pattern frame,
% given its height h and width w.
%
% The framedef.mp that frame.go writes is generated output: it spells out the
% coordinates for one size, so changing the size means running Go again. This
% file builds the same frame in MetaPost alone. The size is fixed at drawing
% time, so one document can use several sizes.
%
%   input knight-frame;
%   beginfig(1); frame(103, 73, black, white, .3pt); endfig;
%
% Each of h and w must leave a remainder of 1 when divided by 6. But 7 works only
% for 7x7; otherwise a side must be 13 or more -- a knot takes up eight rows at its
% corner, so a seven-row side has no room for four of them. 7x7 is a base case
% outside the construction and is recorded separately below.
%
% What frame.go finds out by filtering and searching, this file takes from a
% table. So the macro is straight-line drawing with no filtering, no removal of
% duplicates and no search. For every admissible h and w it yields the same frame
% as frame.go, for four reasons. Let Nh=6p+1 and Nw=6q+1.
%
% One. isBorder is always true, so no edge is ever cut. The tables alone show
% it -- module cells have row at most 2, so r<3 holds unconditionally, and in all
% four knots the cells with row 3 or more have column at most 2, so c<3 holds
% unconditionally. This does not depend on the size.
%
% Two. There are no duplicate edges. The only overlaps are knot-module,
% module-module and knot-knot (when a side has 13 cells), and all three are local
% configurations independent of the size, because a knight's move spans at most
% two columns and the pieces overlap by exactly two columns. Over 16 sizes that
% cover all three x 256 arrangements, there were 0 duplicates.
%
% Three. The set of corner arrangements that work depends only on
% (p mod 4, q mod 4). A side with m modules is summed up by the pairing
% pattern(m) that connects the ports at its two ends (it never has an inner
% cycle), and laying one more module touches only the right-hand port, so
% pattern(m+1)=G(pattern(m)) is a deterministic recurrence. For m=1..9,
% pattern(m+4)=pattern(m), so by induction the period is 4 for all m>=1. A side
% of 6t+1 has m=t-2, so this is exactly the period 4 in p and q. Only m=0 (a side
% of 13 cells) lies outside the induction, but then the period in the other axis
% still holds, and checking 13x13 alone covers it. The base was consistent for
% p,q=2..10 (81 sizes, all sixteen residue classes). The rule for choosing (0123
% first, otherwise the smallest code) is also the same as frame.go's, so the
% chosen arrangements agree.
%
% Four. The same arrangement draws the same edges. Same tables, same transforms,
% same offsets, and no filtering or removal of duplicates, so it holds by
% construction. For 169 sizes (p,q=2..14) the sets of EPS line segments were
% compared with framedef.mp, with 0 mismatches.
%
% The induction in Three is a check by program of the recurrence's period, and
% "those three are the only overlaps" in Two is a geometric argument. Neither is a
% theorem proved by hand.
%
% On the other hand, the checks that frame.go makes (whether there is a single
% cycle, the material fingerprint) are not here. The principles and their checks
% are in frame.gw; this file is a light version that uses the results.
%
% There is just one place where the two really part ways. MetaPost's numbers are
% limited to 4096, and the coordinate (N-1)/2*6 has to fit, so when N exceeds
% about 1365 this file overflows while frame.go is fine.

numeric uu; uu := 6;   % the size of one cell

vardef md(expr a, b) = a - b*floor(a/b) enddef;

% The module -- the star pattern of period six that fills a straight side.
% 18 edges: if every degree is 2 there are as many edges as cells, and one period
% has 6x3 = 18 cells.
pair moda[], modb[]; numeric nmod; nmod := 0;
def m(expr ra, ca, rb, cb) =
  nmod := nmod + 1; moda[nmod] := (ra,ca); modb[nmod] := (rb,cb);
enddef;
  m(0,0,1,2); m(1,0,2,2); m(0,1,1,3);
  m(1,1,0,3); m(2,1,1,3); m(2,1,0,2);
  m(0,2,2,3); m(1,2,2,4); m(2,2,1,4);
  m(0,3,1,5); m(2,3,0,4); m(0,4,2,5);
  m(1,4,2,6); m(2,4,1,6); m(0,5,1,7);
  m(0,5,2,6); m(1,5,0,7); m(2,5,0,6);

% The knots -- four patterns that turn the corners. Each has 30 edges, and 30 is a
% constant independent of the size. The crucial point is that the four are not
% all the same. Only knots 1 and 2 have the same shape, so there are really three
% kinds.
pair kna[][], knb[][]; numeric nkn[], cur;
def kb(expr j) = cur := j; nkn[j] := 0; enddef;
def k(expr ra, ca, rb, cb) =
  nkn[cur] := nkn[cur] + 1; kna[cur][nkn[cur]] := (ra,ca); knb[cur][nkn[cur]] := (rb,cb);
enddef;
  kb(0);
  k(0,0,1,2); k(0,0,2,1); k(0,1,1,3);
  k(0,1,2,2); k(0,2,1,0); k(0,2,1,4);
  k(0,3,2,2); k(0,3,2,4); k(0,4,1,6);
  k(0,4,2,5); k(0,5,2,4); k(0,6,1,4);
  k(1,0,3,1); k(1,1,2,3); k(1,1,3,0);
  k(1,2,2,0); k(1,3,2,5); k(1,5,2,3);
  k(2,0,3,2); k(2,1,4,0); k(3,0,4,2);
  k(3,1,5,2); k(3,2,5,1); k(4,0,6,1);
  k(4,1,6,0); k(4,1,6,2); k(4,2,5,0);
  k(5,0,6,2); k(5,1,7,0); k(5,2,7,1);
  kb(1);
  k(0,0,1,2); k(0,0,2,1); k(0,1,1,3);
  k(0,1,2,0); k(0,2,1,0); k(0,2,1,4);
  k(0,3,1,1); k(0,3,2,4); k(0,4,1,6);
  k(0,4,2,5); k(0,5,2,4); k(0,6,1,4);
  k(1,0,2,2); k(1,1,2,3); k(1,2,3,1);
  k(1,3,2,5); k(1,5,2,3); k(2,0,3,2);
  k(2,1,4,0); k(2,2,3,0); k(3,0,4,2);
  k(3,1,5,2); k(3,2,5,1); k(4,0,6,1);
  k(4,1,6,0); k(4,1,6,2); k(4,2,5,0);
  k(5,0,6,2); k(5,1,7,0); k(5,2,7,1);
  kb(2);
  k(0,0,1,2); k(0,0,2,1); k(0,1,1,3);
  k(0,1,2,0); k(0,2,1,0); k(0,2,1,4);
  k(0,3,1,1); k(0,3,2,4); k(0,4,1,6);
  k(0,4,2,5); k(0,5,2,4); k(0,6,1,4);
  k(1,0,2,2); k(1,1,2,3); k(1,2,3,1);
  k(1,3,2,5); k(1,5,2,3); k(2,0,3,2);
  k(2,1,4,0); k(2,2,3,0); k(3,0,4,2);
  k(3,1,5,2); k(3,2,5,1); k(4,0,6,1);
  k(4,1,6,0); k(4,1,6,2); k(4,2,5,0);
  k(5,0,6,2); k(5,1,7,0); k(5,2,7,1);
  kb(3);
  k(0,0,1,2); k(0,0,2,1); k(0,1,1,3);
  k(0,1,2,2); k(0,2,1,0); k(0,2,1,4);
  k(0,3,1,1); k(0,3,2,4); k(0,4,1,6);
  k(0,4,2,5); k(0,5,2,4); k(0,6,1,4);
  k(1,0,3,1); k(1,1,2,3); k(1,2,2,0);
  k(1,3,2,5); k(1,5,2,3); k(2,0,3,2);
  k(2,1,4,0); k(2,2,3,0); k(3,0,4,2);
  k(3,1,5,2); k(3,2,5,1); k(4,0,6,1);
  k(4,1,6,0); k(4,1,6,2); k(4,2,5,0);
  k(5,0,6,2); k(5,1,7,0); k(5,2,7,1);

% 7x7 -- the base case this construction grew out of. A knot takes up eight rows
% at its corner, so four of them cannot be overlaid on a seven-row board. It is
% not for lack of material -- laying the four knots as they are piles up 70
% edges where only 48 are needed, and Knuth's 48 are all among those 70. The
% construction just can't tell which 48 they are (there are 19 subsets in which
% every degree is 2, and seven of them are closed tours). The details are counted
% in frames/frames.gw.
%
% So for this size alone, instead of assembling tables we copy the footprints
% Knuth wrote down: forty-eight characters giving the knight's direction of
% travel, 0..7, as it goes around the board, and 48 matches the number of cells
% in a border three cells wide, 12*7-36. It is the same string as in frames.gw,
% but there coordinates are doubled, so each step moves twice as far. Here they
% are cell coordinates, so we just add the direction, starting at cell (0,0).
pair jump[];
  jump[0] := (1,2);  jump[1] := (2,1);  jump[2] := (-1,2); jump[3] := (-2,1);
  jump[4] := (1,-2); jump[5] := (2,-1); jump[6] := (-1,-2); jump[7] := (-2,-1);
string walk; walk := "040573030550737575700346415212657520262750564737";

% Which knot goes in which corner. The four digits are packed into one base-4
% number (0123 -> 228). Knuth's 0123 works only when p mod 4 is 0 or 1 -- it does
% not depend on q, because the arrangement tells the four corners apart, and the
% top and bottom sides use Nw while the left and right sides use Nh. The other
% eight cases are in the table below.
numeric atbl[][];
  atbl[2][0] :=  53;   % 1130
  atbl[2][1] :=  13;   % 1300
  atbl[2][2] :=  21;   % 1110
  atbl[2][3] :=  13;   % 1300
  atbl[3][0] :=  19;   % 3010
  atbl[3][1] :=  13;   % 1300
  atbl[3][2] :=  19;   % 3010
  atbl[3][3] :=  13;   % 1300

vardef asgcode(expr p, q) =
  if (md(p,4)=0) or (md(p,4)=1): 228 else: atbl[md(p,4)][md(q,4)] fi
enddef;

% Cells are stored as (row,column) pairs, so moving them to the four sides takes
% just one conditional.
% 0 top: c goes right. 1 right: c goes down. 2 bottom: c goes left. 3 left: c
% goes up.
vardef xf(expr i, nh, nw, z) =
  if i=0: z
  elseif i=1: (ypart z, nw-1-xpart z)
  elseif i=2: (nh-1-xpart z, nw-1-ypart z)
  else: (nh-1-ypart z, xpart z) fi
enddef;

% From a cell to a point on paper. The center is the origin, and rows grow
% downward.
vardef pos(expr nh, nw, z) =
  ((ypart z - (nw-1)/2)*uu, -(xpart z - (nh-1)/2)*uu)
enddef;

% line is the line color, bg the background color, pw the line width. They are
% expr parameters, so named colors, RGB triples and CMYK quadruples all work.
def frame(expr h, w, line, bg, pw) =
begingroup
  save p, q, cd, sl, aa, i, j, off, xr, yr, zc, zn;
  numeric p, q, cd, sl[], aa[], i, j, off, xr, yr;
  pair zc, zn;
  xr := (w-1)/2*uu; yr := (h-1)/2*uu;
  fill (-xr,-yr)--(xr,-yr)--(xr,yr)--(-xr,yr)--cycle withcolor bg;
  drawoptions(withpen pencircle scaled pw withcolor line);
  if (h=7) and (w=7):
    % The base case only has to follow the footprints. The last step returns to
    % the first cell.
    zc := (0,0);
    for i = 0 upto length(walk)-1:
      zn := zc + jump[scantokens substring (i,i+1) of walk];
      draw pos(h,w,zc) -- pos(h,w,zn);
      zc := zn;
    endfor
  else:
    p := (h-1)/6; q := (w-1)/6;
    cd := asgcode(p,q);
    for i = 0 upto 3: aa[i] := md(floor(cd/(4**i)), 4); endfor
    sl[0] := w; sl[1] := h; sl[2] := w; sl[3] := h;
    for i = 0 upto 3:
      % Along each side lay modules every six cells, then put a knot at the
      % end. If the side is so short that sl[i]-13 is less than 5, no module is
      % laid at all -- as in 13x13.
      for off = 5 step 6 until sl[i]-13:
        for j = 1 upto nmod:
          draw pos(h,w,xf(i,h,w,moda[j]+(0,off)))
            -- pos(h,w,xf(i,h,w,modb[j]+(0,off)));
        endfor
      endfor
      for j = 1 upto nkn[aa[i]]:
        draw pos(h,w,xf(i,h,w,kna[aa[i]][j]))
          -- pos(h,w,xf(i,h,w,knb[aa[i]][j]));
      endfor
    endfor
  fi
  drawoptions();
endgroup
enddef;
