% frame.mp -- the driver that draws every figure in frame.gw (written by hand).
%
% Figure 1 calls the frame macro of framedef.mp in plain black and white (it is
% the background of every page of the document); the others are illustrations
% for the text. Only the frame is built by frame.go---it alone depends on the
% size given on the command line. The material for the other figures consists of
% constants independent of the size, so it is written out here by hand.
%
%   frame-1.pdf  the frame (from framedef.mp)
%   frame-2.pdf  2-opt joining two cycles into one
%   frame-3.pdf  a frieze of modules (three copies, the middle one red)
%   frame-4.pdf  corner knot 0 (the basic form)
%   frame-5.pdf  corner knots 1 and 2
%   frame-6.pdf  corner knot 3
%   frame-7.pdf  a side as a chain overlapping by two cells (length 31)
%
% The coordinates of figures 3-6 are the knuthMod and knuthCorners tables of
% frame.gw, copied as (row,column). So the coordinates exist twice, and the day
% the tables change, this file must change with them.
%
% To build:  mpost --tex=etex frame.mp   -> frame.1 ...     (EPS)
%            mptopdf frame.[0-9]*        -> frame-1.pdf ... (PDF)
% (Run go run frame.go first to build framedef.mp. The Makefile does it all.)

% Labels are typeset with plain TeX, which has no \small, so we set up by hand
% the one 9pt size that figure 7 uses, from the 9pt cm fonts.
verbatimtex
\font\ninerm=cmr9 \font\ninei=cmmi9 \font\ninesy=cmsy9
\font\sixrm=cmr6 \font\sixi=cmmi6 \font\sixsy=cmsy6
\def\small{\textfont0=\ninerm \scriptfont0=\sixrm \scriptscriptfont0=\fiverm
  \textfont1=\ninei \scriptfont1=\sixi \scriptscriptfont1=\fivei
  \textfont2=\ninesy \scriptfont2=\sixsy \scriptscriptfont2=\fivesy
  \ninerm}
etex

input framedef;

% Figure 1 --- the frame, given the line color, background color and line width.
beginfig(1); frame(black, white, 0.2pt); endfig;

% Figure 2 --- 2-opt. Remove one edge from each of two hexagonal cycles and
% reconnect the ends crosswise, and they become one cycle.

numeric rad, gap, panel;
rad := 24;    % radius of a hexagon
gap := 66;    % distance between the centers of the cycles
panel := 150; % distance to the right-hand panel

pair L[], R[];
def setup(expr dx) =
  for k = 0 upto 5:
    L[k] := (dx,0) + rad * dir(30 + 60k);
    R[k] := (dx + gap,0) + rad * dir(30 + 60k);
  endfor
enddef;

% Draw a hexagon, but skip the one side that starts at vertex s. The left cycle
% omits side 5 (=$L_5L_0$, that is, $a\,b$), the right one side 2 (=$R_2R_3$,
% that is, $c\,d$).
def hexbut(suffix P)(expr s) =
  for k = 0 upto 5:
    if k <> s:
      if k = 5: draw P[5]--P[0]; else: draw P[k]--P[k+1]; fi
    fi
  endfor
  for k = 0 upto 5: fill fullcircle scaled 2.4 shifted P[k]; endfor
enddef;

beginfig(2);
  drawoptions(withpen pencircle scaled .5pt);

  % Left panel: two cycles. The two edges about to be removed are red.
  setup(0);
  hexbut(L, 5); hexbut(R, 2);
  draw L5--L0 withcolor red; draw R2--R3 withcolor red;
  label.urt(btex $a$ etex, L0); label.lrt(btex $b$ etex, L5);
  label.ulft(btex $c$ etex, R2); label.llft(btex $d$ etex, R3);
  label.bot(btex two cycles etex, (gap/2, -rad-7));

  % The arrow.
  drawarrow (gap+32, 0)--(panel-32, 0);
  label.top(btex 2-opt etex, ((gap+panel)/2, 3));

  % Right panel: remove the two edges, reconnect crosswise, and get one cycle.
  setup(panel);
  hexbut(L, 5); hexbut(R, 2);
  draw L0--R2 withcolor red; draw L5--R3 withcolor red;
  label.top(btex $a$ etex, L0); label.bot(btex $b$ etex, L5);
  label.top(btex $c$ etex, R2); label.bot(btex $d$ etex, R3);
  label.bot(btex one cycle etex, (panel+gap/2, -rad-7));

  drawoptions();
endfig;

% Figures 3-6 --- the materials. The knots are not written out three times in
% full. Of the four, only three are different, and those three share twenty-five
% edges, so the shared part (common) is written once and only the places where
% they differ are kept apart. This is exactly the structure frame.gw describes:
% "take away just the red ones and you are back to the basic form".

numeric uu; uu := 8;

% One edge. Rows grow downward, so y is flipped.
def e(expr ra, ca, rb, cb) =
  draw (ca*uu, -ra*uu)--(cb*uu, -rb*uu);
enddef;

def blackpen = drawoptions(withpen pencircle scaled .5pt); enddef;
def redpen   = drawoptions(withpen pencircle scaled .5pt withcolor red); enddef;

% Lay a grid in the shape of a border three cells wide, with a dot in each cell.
% For a module maxr=2, giving a straight strip; for a knot maxr=7, giving an L
% shape. The grid alone shows where on the board each piece sits.
def grid(expr maxr, maxc) =
  drawoptions(withpen pencircle scaled .3pt withcolor .75white);
  for r = 0 upto maxr: for c = 0 upto maxc:
    if (r <= 2) or (c <= 2):
      draw unitsquare scaled uu shifted ((c-.5)*uu, (-r-.5)*uu);
    fi
  endfor endfor
  drawoptions();
  for r = 0 upto maxr: for c = 0 upto maxc:
    if (r <= 2) or (c <= 2):
      fill fullcircle scaled 1.2 shifted (c*uu, -r*uu);
    fi
  endfor endfor
enddef;

% knuthMod -- the module of period 6 for straight sides, eighteen edges.
def modul =
  e(0,0, 1,2); e(0,1, 1,3); e(0,2, 2,3);
  e(0,3, 1,5); e(0,4, 2,5); e(0,5, 1,7);
  e(0,5, 2,6); e(1,0, 2,2); e(1,1, 0,3);
  e(1,2, 2,4); e(1,4, 2,6); e(1,5, 0,7);
  e(2,1, 0,2); e(2,1, 1,3); e(2,2, 1,4);
  e(2,3, 0,4); e(2,4, 1,6); e(2,5, 0,6);
enddef;

% The twenty-five edges the three knots share.
def common =
  e(0,0, 1,2); e(0,0, 2,1); e(0,1, 1,3);
  e(0,2, 1,0); e(0,2, 1,4); e(0,3, 2,4);
  e(0,4, 1,6); e(0,4, 2,5); e(0,5, 2,4);
  e(0,6, 1,4); e(1,1, 2,3); e(1,3, 2,5);
  e(1,5, 2,3); e(2,0, 3,2); e(2,1, 4,0);
  e(3,0, 4,2); e(3,1, 5,2); e(3,2, 5,1);
  e(4,0, 6,1); e(4,1, 6,0); e(4,1, 6,2);
  e(4,2, 5,0); e(5,0, 6,2); e(5,1, 7,0);
  e(5,2, 7,1);
enddef;

% The five that only knot 0 (the basic form) has.
def basefive =
  e(0,1, 2,2); e(0,3, 2,2); e(1,0, 3,1);
  e(1,1, 3,0); e(1,2, 2,0);
enddef;

% The five that only knots 1 and 2 have. They replace those five of the basic
% form.
def altfive =
  e(0,1, 2,0); e(0,3, 1,1); e(1,0, 2,2);
  e(1,2, 3,1); e(2,2, 3,0);
enddef;

% Knot 3 differs in only two: it keeps three of the basic form's five,
def keepthree =
  e(0,1, 2,2); e(1,0, 3,1); e(1,2, 2,0);
enddef;

% and replaces the other two with those of knots 1 and 2.
def swaptwo =
  e(0,3, 1,1); e(2,2, 3,0);
enddef;

% Figure 3 -- the module. On its own the pattern can't be seen, so three copies
% are laid end to end, six cells apart. Only the middle one is red, to point out
% that its eighteen edges make one period.
beginfig(3);
  grid(2, 19);
  blackpen; picture mb; mb := image(modul);
  redpen;   picture mr; mr := image(modul);
  drawoptions();
  draw mb; draw mr shifted (6uu, 0); draw mb shifted (12uu, 0);
endfig;

% Figure 4 -- corner knot 0 (the basic form).
beginfig(4);
  grid(7, 6); blackpen; common; basefive; drawoptions();
endfig;

% Figure 5 -- knots 1 and 2. The five that differ from the basic form are red.
beginfig(5);
  grid(7, 6); blackpen; common; redpen; altfive; drawoptions();
endfig;

% Figure 6 -- knot 3. Only two differ, so only two are red.
beginfig(6);
  grid(7, 6); blackpen; common; keepthree; redpen; swaptwo; drawoptions();
endfig;

% Figure 7 -- where the materials sit along one side, taking a side of length 31
% as the example. The upper tier shows as brackets the ranges of columns covered
% by the knots and modules; the lower tier shows the edges actually placed there.
% Both tiers use the same x scale, so brackets and edges line up column for
% column. Only neighbors overlap, so two rows of brackets suffice: the even
% pieces (the two knots and the middle module) below, the odd ones above, laid
% like bricks. The pieces alternate black and red, in brackets and edges alike,
% so in each overlap the two colors can be seen to mingle. The yellow bands are
% the overlaps, exactly two columns wide everywhere, running from where two
% brackets meet down through the edges. The three edges that the neighboring
% side lends are dashed gray: they are guests here.
% ba/bb are the first and last columns of each piece---the same off = 5, 11, 17
% at which layout lays the modules.

numeric W; W := 31; % length of the example side

numeric ba[], bb[];
ba0 := 0;  bb0 := 6;   % knot at the near corner (horizontal arm)
ba1 := 5;  bb1 := 12;  % module (off=5)
ba2 := 11; bb2 := 18;  % module (off=11)
ba3 := 17; bb3 := 24;  % module (off=17)
ba4 := 23; bb4 := 30;  % knot at the far corner (vertical arm)

% The knot at the far corner reaches this side through xf[1]: strip coordinates
% (r,c) go to (c, W-1-r) on the board, so the strip's rows become columns and its
% columns rows. Substituting this for e draws the same table.
def eright(expr ra, ca, rb, cb) =
  draw ((W-1-ra)*uu, -ca*uu)--((W-1-rb)*uu, -cb*uu);
enddef;

% At that corner the first module (off=5) of the neighboring (right-hand) side
% also reaches in, by three edges---the only three with both ends inside this
% figure. Only with them drawn does the figure agree, edge for edge, with that
% spot of a real 31x31 frame. A module column beyond 2 lands on board row 8,
% outside the figure.
def enext(expr ra, ca, rb, cb) =
  if (ca <= 2) and (cb <= 2):
    draw ((W-1-ra)*uu, -(ca+5)*uu)--((W-1-rb)*uu, -(cb+5)*uu);
  fi
enddef;

% The arms of the two corners hang from the three-row top strip, making a
% squared-off U shape.
def sidegrid =
  drawoptions(withpen pencircle scaled .3pt withcolor .75white);
  for r = 0 upto 7: for c = 0 upto W-1:
    if (r <= 2) or (c <= 2) or (c >= W-3):
      draw unitsquare scaled uu shifted ((c-.5)*uu, (-r-.5)*uu);
    fi
  endfor endfor
  drawoptions();
  for r = 0 upto 7: for c = 0 upto W-1:
    if (r <= 2) or (c <= 2) or (c >= W-3):
      fill fullcircle scaled 1.2 shifted (c*uu, -r*uu);
    fi
  endfor endfor
enddef;

beginfig(7);
  color ink[]; ink0 := black; ink1 := red;   % even pieces, odd pieces
  color band; band := (1, .95, .78);
  numeric yrow[];
  yrow0 := .5uu + 6;  % the lower row of brackets, just above the strip
  yrow1 := yrow0 + 17;

  % The bracket over piece k: a line spanning its columns with ticks hanging
  % from both ends, pulled in a little so neighbors in a row never touch.
  def span(expr k) =
    ((ba[k] - .5)*uu + .6, yrow[k mod 2] - 3)
      --((ba[k] - .5)*uu + .6, yrow[k mod 2])
      --((bb[k] + .5)*uu - .6, yrow[k mod 2])
      --((bb[k] + .5)*uu - .6, yrow[k mod 2] - 3)
  enddef;

  % The overlaps, from the upper row of brackets down to the foot of the strip.
  for p = 5, 11, 17, 23:
    fill unitsquare xscaled 2uu yscaled (yrow1 + 2.5uu + 1)
      shifted ((p-.5)*uu, -2.5uu) withcolor band;
  endfor

  % Upper tier --- the columns covered, as brackets.
  picture lab[];
  lab0 := btex \small knot $0\ldots6$ etex;
  lab1 := btex \small module $5\ldots12$ etex;
  lab2 := btex \small module $11\ldots18$ etex;
  lab3 := btex \small module $17\ldots24$ etex;
  lab4 := btex \small knot $23\ldots30$ etex;
  for k = 0 upto 4:
    draw span(k) withpen pencircle scaled .6pt withcolor ink[k mod 2];
    label.top(lab[k] scaled .88, ((ba[k]+bb[k])/2*uu, yrow[k mod 2] - .5))
      withcolor ink[k mod 2];
  endfor

  % Lower tier --- the edges actually placed there, in the colors of their
  % pieces.
  sidegrid;
  blackpen;
  common; basefive;                                    % near corner: knot 0
  begingroup save e; let e = eright; common; altfive; endgroup;  % far corner: knot 1
  drawoptions(withpen pencircle scaled .5pt withcolor .6white dashed evenly scaled .4);
  begingroup save e; let e = enext; modul; endgroup;   % guests: the next side's first module
  blackpen; picture mb; mb := image(modul);
  redpen;   picture mr; mr := image(modul);
  drawoptions();
  draw mr shifted (5uu, 0); draw mb shifted (11uu, 0); draw mr shifted (17uu, 0);
endfig;

end.
