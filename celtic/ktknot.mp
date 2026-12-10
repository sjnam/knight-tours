% ktknot.mp -- a macro package that draws knight's tours as Celtic knots.
%
% It is based on Chapter 41, "Celtic Knight's Tours", of Knuth's Selected Papers
% on Fun and Games. This one file redraws the figures printed there and the
% hangings on the wall in his photo https://cs.stanford.edu/~knuth/KTg.jpg.
%
% It is used like this.
%
%   beginfig(1);
%     walllook;  uu := 22bp;
%     newtour;  K(0,1); K(2,2); ... ;
%     showknot(false, true, true);
%   endfig;
%
% K records the cells one at a time in the order visited, and showknot weaves
% them into a knot and places it. Its three arguments are closed, vert and grid.
%
%   closed  Is the tour closed? If true, it returns from the last cell to the
%           first.
%   vert    If true, place it as written; if false, lay it on its side, turned
%           90 degrees. Tours are written upright, the way the hangings in the
%           photo hang, so true is the wall look and false the book look.
%   grid    If true, lay the board's grid underneath.
%
% uu is used by K as soon as a cell is recorded, so it must be set before
% newtour.
%
% After calling a look you may still change individual settings. A look does
% nothing but set the parameters all at once, so later assignments win. For
% instance, to double the margin band around the board or to remove it:
%
%   walllook;  uu := 22bp;  brim := 1.2;   % a wider band
%   walllook;  uu := 22bp;  brim := 0;     % no band, grid out to the edge
%
% The same goes for relief and cast, which make the cord stand out. They default
% to 0, so left alone the knot comes out flat.
%
%   paperlook;  uu := 26bp;  relief := 1.1;  cast := .05;
%
% Why it becomes a knot is explained at the start of Chapter 41. If a closed
% curve in the plane passes through no point more than twice, it can be woven
% over and under alternately at every crossing. Gauss wrote this down without
% proof in his notebook on 30 December 1844. So it is enough to follow the path
% and mark the crossings over, under, over, under in turn. drawknot checks that
% the second pass through each crossing gets the opposite of the first.
%
% This file stands alone---it inputs nothing and has no TeX labels.

% The cord width defaults to about 0.11 of a cell, to match the hangings in
% the photo.
numeric uu;   uu   := 22bp;    % the size of one cell
numeric hw;   hw   := .054;    % half-width of the ribbon (in cells)
numeric gap;  gap  := .032;    % gap from a lower strand to the upper outline
numeric bulb; bulb := 2.2;     % radius of the beads ending an open tour
numeric wire; wire := .4bp;    % width of the outline. 0 means no outline.
boolean roundjoin;             % true: join corners round, like a real cord;
roundjoin := true;             % false: miter them, pointed like a star.
numeric bend; bend := 1;       % outer arc radius of round joins (half-widths);
                               % 1 is the sharpest, larger is blunter.

% Three things make the cord stand out from the paper. lit says where the light
% comes from, relief varies the outline width according to that light, and cast
% throws the shadow of an upper strand onto the strand below. relief and cast
% default to 0, so left alone the knot is drawn flat as before. The figures in
% Knuth's book are flat too.
numeric lit;    lit    := 135; % direction of the light; 135 = upper left
numeric relief; relief := 0;   % extra width away from the light (x wire)
numeric cast;   cast   := 0;   % shadow length on a cut end (in cells)
color shade;    shade  := .72white;  % color of the shadow

color ink;   ink   := black;   % color of the ribbon's outline
color pulp;  pulp  := white;   % color inside the ribbon
color mesh;  mesh  := .78white;% color of the tile outlines
color tilea; tilea := white;   % color of the dark cells (column+row even)
color tileb; tileb := white;   % color of the light cells (column+row odd)
color slab;  slab  := white;   % color of the margin around the board
color hair;   hair  := black;  % color of a thin line in place of a ribbon.
numeric hairw; hairw := .5pt;  % Unused here; it lets figures that only borrow
                               % the grid, like frieze.mp, follow the look.
numeric brim; brim := .6;      % margin band around the board (in cells); with 0
                               % no band, the grid fills the figure.
numeric seam; seam := .08;     % gap between tiles (in cells)
numeric bevel; bevel := 0;     % corner radius of the tiles (in cells)
numeric rim;  rim  := .4bp;    % width of the tile outlines
numeric tilephase;             % 0: upper-left cell dark, 1: light. It depends
tilephase := 0;                % on the board's phase on the wall's tiles.

% Two looks. Paper is the form printed in Knuth's book: a white background with
% only a thin outline, and corners mitered into long points like stars. Wall is
% the hangings in his photo: white cord standing out on black, with rounded
% corners as a real cord has.
%
% For the wall, bend is 1.8. That is the value at which the tips at the sharpest
% corners (36.87 degrees) look most like the hangings in the photo. 1.5 was too
% pointed and 2.0 too flat at the tip.
def paperlook =
  ink := black; pulp := white; slab := white; mesh := .78white;
  tilea := white; tileb := white; tilephase := 0;
  hair := black; hairw := .5pt;
  brim := .6; seam := .08; bevel := 0; rim := .4bp;
  hw := .038; gap := 0;    bulb := 2.0; wire := .4bp; roundjoin := true;
  bend := 1;
  lit := 135; relief := 0; cast := 0; shade := .72white;
enddef;
def walllook =
  ink := black; pulp := white; slab := .075white;
  tilea := .10white; tileb := .17white; mesh := .38white; tilephase := 0;
  hair := white; hairw := .8pt;
  brim := .6; seam := .17; bevel := .04; rim := .7bp;
  hw := .054; gap := .032; bulb := 2.2; wire := 0; roundjoin := true;
  bend := 1.8;
  relief := 0; cast := 0;
enddef;

% ============================================================================
% Recording a tour
% ============================================================================
% In cell (x,y), x is the column and y the row, and rows grow downward.
% Screen coordinates flip y.

numeric tn; pair tv[];
def newtour = tn := 0; enddef;
def K(expr x, y) = tv[tn] := (x*uu, -y*uu); tn := tn + 1; enddef;

% The board's position is recorded in two points, blo and bhi. There are two
% ways to set them: measureboard measures the recorded tour, and setboard sets
% them directly from the number of columns and rows. backdrop and gridboard look
% only at blo and bhi, so a figure without a tour can borrow the grid too, as
% frieze.mp does. But one of the two must be called first.
pair blo, bhi;
def setboard(expr nc, nr) =
  blo := (-.5uu, -(nr - .5)*uu);
  bhi := ((nc - .5)*uu, .5uu);
enddef;

% Call this only after the whole tour has been recorded.
def measureboard =
  blo := bhi := tv[0];
  for i = 1 upto tn-1:
    blo := (min(xpart blo, xpart tv[i]), min(ypart blo, ypart tv[i]));
    bhi := (max(xpart bhi, xpart tv[i]), max(ypart bhi, ypart tv[i]));
  endfor
  blo := blo - (.5uu, .5uu); bhi := bhi + (.5uu, .5uu);
enddef;

% The background. mg is the extra margin around the board (in cells).
def backdrop(expr mg) =
  fill (blo - (mg*uu, mg*uu)) -- (xpart bhi + mg*uu, ypart blo - mg*uu)
    -- (bhi + (mg*uu, mg*uu)) -- (xpart blo - mg*uu, ypart bhi + mg*uu)
    -- cycle withcolor slab;
enddef;

% The grid. As in the hangings in the photo, it is laid as tiles slightly apart
% from one another, alternating dark and light as on a chessboard: cells whose
% column plus row is even are dark, odd ones light. In the photo the tiles grow
% slightly lighter toward the bottom, but that is the lighting, so it is not
% followed here.
%
% What makes the grid visible is not the shading of the faces but the outlines.
% The tiles in the photo have outlines far lighter than the faces, and lighter
% than the gaps too. Judged by its face alone a dark cell is hard to tell from
% the gap, yet that one light outline sets it off clearly. That is how it can
% catch the eye without standing out. At first I made the outline dark,
% .22white, and it was lost in the faces and the grid looked blurred. The gaps
% are fairly wide, and the four corners are rounded just a little (radius 0.04
% of a cell). That is why tiles are drawn with tilepath rather than unitsquare.
%
% Drawing positions are counted from the lower left, but cell rows are numbered
% from the top, so line cy from the bottom is line nr-1-cy from the top. That
% much is undone when checking parity. Which cells are dark differs from hanging
% to hanging, because the whole wall is one sheet of tiles and each board sits
% on it at its own phase. In fact the 3x16 at the top left has a dark upper-left
% cell, while the 6x6 at the top right has a light one. So tilephase can flip
% it.

% The outline of one tile: a square of side s with its four corners rounded to
% radius r. If r is 0, it falls back to a square unitsquare. Bezier curves
% imitate the quarter circles well enough.
vardef tilepath(expr s, r) =
  if r <= 0: unitsquare scaled s
  else:
    (r,0) -- (s-r,0){right} .. {up}(s,r) -- (s,s-r){up} .. {left}(s-r,s)
      -- (r,s){left} .. {down}(0,s-r) -- (0,r){down} .. {right}cycle
  fi
enddef;

def gridboard =
  begingroup
    save nc, nr, cx, cy, side, tile;
    numeric nc, nr, cx, cy, side; path tile;
    nc := round((xpart bhi - xpart blo)/uu);
    nr := round((ypart bhi - ypart blo)/uu);
    side := (1 - seam)*uu;
    for cx = 0 upto nc-1: for cy = 0 upto nr-1:
      tile := tilepath(side, bevel*uu)
                shifted (blo + ((cx + .5seam)*uu, (cy + .5seam)*uu));
      fill tile withcolor
        if (cx + nr - 1 - cy + tilephase) mod 2 = 0: tilea else: tileb fi;
      if rim > 0: draw tile withpen pencircle scaled rim withcolor mesh; fi
    endfor endfor
  endgroup
enddef;

% Place one knot according to the parameters. The trick is to combine
% background, grid and knot into one picture and then rotate it. Drawn
% separately and then rotated, the grid alone would stay in place.
% Laying it on its side turns the light too: rotating the picture by -90 degrees
% makes light from the upper left come from the upper right. So before drawing,
% lit is turned back by 90 degrees. That way, upright or on its side, the light
% on paper always comes from the upper left.
def showknot(expr closed, vert, grid) =
  begingroup
    save pp, keeplit; picture pp; numeric keeplit;
    keeplit := lit;
    if not vert: lit := lit + 90; fi
    pp := image(
      measureboard;
      backdrop(brim);
      if grid: gridboard; fi
      drawknot(closed);
    );
    lit := keeplit;
    draw if vert: pp else: pp rotated -90 fi;
  endgroup
enddef;

% ============================================================================
% Small tools
% ============================================================================

% Where two lines meet. intersectionpoint only looks at segments, so they are
% extended generously. Two consecutive moves of a knight's tour meet at 36.87,
% 53.13 or 90 degrees only, never in parallel. So a miter can always be found.
numeric far; far := 12uu;
vardef xline(expr p, u, q, v) =
  ((p - far*u) -- (p + far*u)) intersectionpoint ((q - far*v) -- (q + far*v))
enddef;

% A circular arc with center c and radius r, counterclockwise from angle aa
% to angle bb.
vardef arcpath(expr c, r, aa, bb) =
  save m, k; numeric m, k;
  m := bb; forever: exitif m > aa; m := m + 360; endfor
  (for k = 0 step 6 until m-aa-3: (c + r*dir(aa+k)) .. endfor (c + r*dir m))
enddef;

% The pen width for one side of an outline. n is the unit normal pointing to the
% outside of that side. Sides facing the light keep wire as is; only the sides
% away from it get thicker. I tried the opposite as well, thinning the side that
% faces the light, but then the lit side got thinner than 0.2bp and could break
% up in print, so only one side grows.
vardef edgepen(expr n) =
  wire*(1 + relief*.5*(1 - (n dotprod dir lit)))
enddef;

% Stroke a circular arc. Along an arc the outward normal changes from place to
% place, so the arc is cut into 6-degree pieces, each with its own width. The
% direction pointing out from the center is the outward normal at that spot.
% If relief is 0 the width is uniform anyway, so the whole arcpath is stroked
% at once. Cutting it into pieces would turn the Bezier into straight
% segments---by less than a thousandth of the radius, to be sure---and I want
% the figure with relief off to match, stroke for stroke, the figure from before
% relief existed.
def drawarc(expr c, r, aa, bb) =
  if relief = 0:
    draw arcpath(c, r, aa, bb) withpen pencircle scaled wire withcolor ink;
  else:
    begingroup
      save m, k, t; numeric m, k, t;
      m := bb; forever: exitif m > aa; m := m + 360; endfor
      k := aa;
      forever:
        t := min(k + 6, m);
        draw (c + r*dir k) -- (c + r*dir t)
          withpen pencircle scaled edgepen(dir(.5(k+t))) withcolor ink;
        k := t;
        exitif k >= m;
      endfor
    endgroup
  fi
enddef;

% ============================================================================
% Weaving the knot
% ============================================================================
% There are four jobs.
%   1. Find the miter points on both sides of the ribbon at every vertex.
%   2. Find every place where moves cross, and sort each move's crossings by
%      distance.
%   3. Follow the path, marking the crossings over and under alternately.
%   4. Cut away the places that pass under, and draw a ribbon for each piece
%      left.
%
% Step 4 is the trick. Once the cuts are made, no two pieces overlap, so the
% order of drawing doesn't matter. Unlike the usual method of painting from the
% bottom up, it doesn't care what the background is: white paper or a black
% wall hanging are drawn by the same code.

def drawknot(expr closed) =
begingroup
  save cyc, ne, i, j, k, l, c, o, d, seq, nx, dr, nm, ln, tt, newcut;
  save den, kl, kr, hp, sal, sar, sbl, sbr, sL, sR, back;
  save LA, RA, LB, RB, cea, ceb, cta, ctb, cov, cst, xn, xc, xs;
  save cn, caL, caR, cbL, cbR;
  boolean cyc, newcut;
  numeric ne, i, j, k, l, c, o, d, seq, nx, ln[];
  numeric den, kl, kr, hp, sal, sar, sbl, sbr, sL, sR, back;
  pair dr[], nm[], LA[], RA[], LB[], RB[], tt;
  numeric cea[], ceb[], cta[], ctb[], cov[], cst[];
  numeric xn[], xc[][], xs[][];
  numeric cn[], caL[][], caR[][], cbL[][], cbR[][];

  cyc := closed;
  ne := if cyc: tn else: tn - 1 fi;
  tv[tn] := tv[0];                 % repeat the first cell to close the tour

  measuresteps;
  corners;
  findcrossings;
  weave;
  cutunders;
  if not cyc: capends; fi
  drawribbons;
  if roundjoin: roundjoins; fi
  if not cyc: captips; fi
endgroup
enddef;

def measuresteps =
  for k = 0 upto ne-1:
    dr[k] := unitvector(tv[k+1] - tv[k]);
    nm[k] := dr[k] rotated 90;
    ln[k] := abs(tv[k+1] - tv[k]);
  endfor
enddef;

% For each move, find the four corners of the ribbon on its two sides. LA and
% RA are at the end where the move starts, LB and RB where it ends. First all
% four are set perpendicular to the move; they are adjusted only where it turns.
%
% With miter joins, at a 36.87-degree turn the corner reaches out about three
% half-widths, pointed like the tip of a star. Those are the long horns seen in
% the figures of Knuth's book. A real cord, by contrast, turns round. With round
% joins the inside is still gathered with a miter---so that the outlines of the
% two ribbons meet at one point, leaving no stray lines inside---and only the
% outside is left open, to be filled later with a sector.
%
% The radius of the outer arc is bend (in half-widths). If bend is 1, the arc
% turns about the vertex and the end of the ribbon can stay perpendicular to the
% move; if it is larger, the points where the arc touches the two outer lines
% pull back from the vertex. The ribbon must pull back as much, or it pokes out
% past the arc. The distance it pulls back is back. If psi is the turning angle,
% it is (bend-1)*hw*uu*tan(psi/2); since the move directions are unit vectors,
% sin psi is just d and cos psi the dot product, so tan(psi/2) comes directly
% as |d|/(1+dot product).
def corners =
  for k = 0 upto ne-1:
    LA[k] := tv[k]   + hw*uu*nm[k];  RA[k] := tv[k]   - hw*uu*nm[k];
    LB[k] := tv[k+1] + hw*uu*nm[k];  RB[k] := tv[k+1] - hw*uu*nm[k];
  endfor
  for i = 0 upto tn-1:
    if cyc or ((i > 0) and (i < tn-1)):
      k := if i > 0: i-1 else: ne-1 fi;
      d := xpart dr[k] * ypart dr[i] - ypart dr[k] * xpart dr[i];
      if abs(d) > .0001:            % two parallel moves don't turn, so leave them
        if (d > 0) or (not roundjoin):     % d>0 turns left, so the inside is left
          LB[k] := xline(LA[k], dr[k], LA[i], dr[i]);  LA[i] := LB[k];
        fi
        if (d < 0) or (not roundjoin):
          RB[k] := xline(RA[k], dr[k], RA[i], dr[i]);  RA[i] := RB[k];
        fi
        if roundjoin:
          back := (bend - 1)*hw*uu*abs(d)/(1 + (dr[k] dotprod dr[i]));
          if d > 0: RB[k] := RB[k] - back*dr[k];  RA[i] := RA[i] + back*dr[i];
          else:     LB[k] := LB[k] - back*dr[k];  LA[i] := LA[i] + back*dr[i];
          fi
        fi
      fi
    fi
  endfor
enddef;

% With round joins, fill the gap left on the outside of a turn with a sector.
% It is closed all the way to the inner miter point, so no gap can appear, and
% only the outer arc is stroked as outline. The center of the arc lies one
% radius inward from the pulled-back end of the ribbon. That way the arc is
% exactly tangent to the two outer lines.
def roundjoins =
  for i = 0 upto tn-1:
    if cyc or ((i > 0) and (i < tn-1)):
      k := if i > 0: i-1 else: ne-1 fi;
      d := xpart dr[k] * ypart dr[i] - ypart dr[k] * xpart dr[i];
      if abs(d) > .0001:
        if d > 0:                                      % outside is the right
          wedge(RB[k] + bend*hw*uu*nm[k], RB[k], RA[i], LB[k]);
        else:                                          % outside is the left
          wedge(LB[k] - bend*hw*uu*nm[k], LA[i], LB[k], RB[k]);
        fi
      fi
    fi
  endfor
enddef;

def wedge(expr c, pa, pb, ip) =
  begingroup
    save p; path p;
    p := arcpath(c, bend*hw*uu, angle(pa - c), angle(pb - c));
    fill p -- ip -- cycle withcolor pulp;
    if wire > 0: drawarc(c, bend*hw*uu, angle(pa - c), angle(pb - c)); fi
  endgroup
enddef;

% Skip pairs of moves that share a vertex. A knight's move contains no lattice
% point in its interior (gcd(1,2)=1), so a move never passes through the end of
% another. So every meeting is between the interiors of two moves.
def findcrossings =
  nx := 0;
  for k = 0 upto ne-1: xn[k] := 0; endfor
  for k = 0 upto ne-2: for l = k+1 upto ne-1:
    if (l <> k+1) and ((k <> 0) or (l <> ne-1) or (not cyc)):
      tt := (tv[k] -- tv[k+1]) intersectiontimes (tv[l] -- tv[l+1]);
      if xpart tt > 0:
        cea[nx] := k; ceb[nx] := l;
        cta[nx] := (xpart tt)*ln[k]; ctb[nx] := (ypart tt)*ln[l];
        cov[nx] := -1; cst[nx] := 0;
        addcross(k, cta[nx], nx);  addcross(l, ctb[nx], nx);
        nx := nx + 1;
      fi
    fi
  endfor endfor
enddef;

% Insert crossing c on move k at distance s. This is insertion sort.
def addcross(expr k, s, c) =
  begingroup
    save j; numeric j; j := xn[k];
    forever:
      exitif j = 0;
      exitif xs[k][j-1] <= s;
      xs[k][j] := xs[k][j-1]; xc[k][j] := xc[k][j-1]; j := j - 1;
    endfor
    xs[k][j] := s; xc[k][j] := c; xn[k] := xn[k] + 1;
  endgroup
enddef;

% Follow the path and raise every even-numbered meeting. By Gauss's theorem the
% second meeting at a crossing always comes an odd number of steps later, so
% over and under never conflict. If they do, the tour cannot be woven into a
% knot, and we say so out loud.
def weave =
  seq := 0;
  for k = 0 upto ne-1: for j = 0 upto xn[k]-1:
    c := xc[k][j];
    if seq mod 2 = 0: cov[c] := k; cst[c] := cst[c] + 1; fi
    seq := seq + 1;
  endfor endfor
  for c = 0 upto nx-1:
    if cst[c] <> 1:
      message "! This tour cannot be woven into a Celtic knot (crossing " & decimal c & ").";
    fi
  endfor
enddef;

% Measure where to cut a strand that passes under. This is the most important
% point in imitating Knuth's figures. Cutting straight across, perpendicular to
% the move, won't do---where strands cross at a slant, the cut would be out of
% line with the upper strand and look awkward. In Knuth's figures, each of the
% two outlines of the lower strand runs up to the outline of the upper strand.
% That is, the cutting line is parallel not to the move but to the {\it upper
% strand}. So the left and right sides of the lower strand are cut at different
% distances, and the cut is slanted.
%
% How to measure. Let f be the signed distance from the center line of the
% upper strand o. A point on the left outline of the lower strand k at distance
% s has f = kl + s*den, where den is the dot product of dr[k] and nm[o], that
% is, sin theta. Solve for the s at which this is +-(half-width+gap). The right
% outline is solved the same way with kr. The four values so found are the ends
% of the two cuts.
def cutunders =
  for k = 0 upto ne-1: cn[k] := 0; endfor
  for k = 0 upto ne-1: for j = 0 upto xn[k]-1:
    c := xc[k][j];
    if cov[c] <> k:
      o := if cea[c] = k: ceb[c] else: cea[c] fi;
      den := dr[k] dotprod nm[o];
      d   := (tv[k] - tv[o]) dotprod nm[o];
      kl  := d + hw*uu*(nm[k] dotprod nm[o]);
      kr  := d - hw*uu*(nm[k] dotprod nm[o]);
      hp  := if den > 0: (hw + gap)*uu else: -(hw + gap)*uu fi;
      sal := (-hp - kl)/den;  sar := (-hp - kr)/den;   % entering the upper strand
      sbl := ( hp - kl)/den;  sbr := ( hp - kr)/den;   % where it leaves
      newcut := true;                        % MetaPost's and evaluates both sides,
      if cn[k] > 0:                          % so ask apart lest the index be -1
        if max(cbL[k][cn[k]-1], cbR[k][cn[k]-1]) >= min(sal, sar):
          if max(sbl, sbr) > max(cbL[k][cn[k]-1], cbR[k][cn[k]-1]):
            cbL[k][cn[k]-1] := sbl;  cbR[k][cn[k]-1] := sbr;   % merge with an overlapping one
          fi
          newcut := false;
        fi
      fi
      if newcut:
        caL[k][cn[k]] := sal;  caR[k][cn[k]] := sar;
        cbL[k][cn[k]] := sbl;  cbR[k][cn[k]] := sbr;
        cn[k] := cn[k] + 1;
      fi
    fi
  endfor endfor
enddef;

def drawribbons =
  for k = 0 upto ne-1:
    sL := 0; sR := 0;
    for j = 0 upto cn[k]-1:
      if min(caL[k][j], caR[k][j]) > max(sL, sR):
        ribbon(k, sL, sR, caL[k][j], caR[k][j]);
      fi
      sL := cbL[k][j];  sR := cbR[k][j];
    endfor
    if ln[k] > max(sL, sR): ribbon(k, sL, sR, ln[k], ln[k]); fi
  endfor
enddef;

% Draw one piece of move k as a ribbon. The left outline runs from saL to sbL,
% the right from saR to sbR. Because the four are independent, the cut is
% slanted. If an end reaches a vertex (distance 0, or at least the move's
% length), the corners found earlier are used as they are.
def ribbon(expr k, saL, saR, sbL, sbR) =
  begingroup
    save la, lb, ra, rb, cl; pair la, lb, ra, rb; numeric cl;
    la := if saL <= 0: LA[k] else: tv[k] + saL*dr[k] + hw*uu*nm[k] fi;
    ra := if saR <= 0: RA[k] else: tv[k] + saR*dr[k] - hw*uu*nm[k] fi;
    lb := if sbL >= ln[k]: LB[k] else: tv[k] + sbL*dr[k] + hw*uu*nm[k] fi;
    rb := if sbR >= ln[k]: RB[k] else: tv[k] + sbR*dr[k] - hw*uu*nm[k] fi;
    fill la -- lb -- rb -- ra -- cycle withcolor pulp;
    if cast > 0:
      cl := min(cast*uu,
                .4*(min(min(sbL, sbR), ln[k]) - max(max(saL, saR), 0)));
      if cl > 0: shadowends(k, saL, saR, sbL, sbR, la, ra, lb, rb, cl); fi
    fi
    if wire > 0:
      draw la -- lb withpen pencircle scaled edgepen(nm[k]) withcolor ink;
      draw ra -- rb withpen pencircle scaled edgepen(-nm[k]) withcolor ink;
    fi
  endgroup
enddef;

% The shadow an upper strand casts on the lower strand. The upper strand makes
% two cuts in a move---one where it passed before and one where it will pass
% later---but the shadow falls on only one of them. With light coming from lit,
% the shadow falls the other way, so the cut end from which the ribbon runs in
% the same general direction as -dir lit is in shade. The cut is slanted, so
% the shadow is laid as a parallelogram parallel to the cut. If the piece is
% short, the shadow shrinks to two fifths of its length.
def shadowends(expr k, saL, saR, sbL, sbR, la, ra, lb, rb, cl) =
  if max(saL, saR) > 0:
    if (dr[k] dotprod dir lit) < 0:
      fill la -- ra -- (ra + cl*dr[k]) -- (la + cl*dr[k]) -- cycle
        withcolor shade;
    fi
  fi
  if min(sbL, sbR) < ln[k]:
    if (dr[k] dotprod dir lit) > 0:
      fill lb -- rb -- (rb - cl*dr[k]) -- (lb - cl*dr[k]) -- cycle
        withcolor shade;
    fi
  fi
enddef;

% Put beads on the two ends of an open tour. A bead is a full circle centered on
% the end cell, with a radius bulb times the ribbon's half-width, so it is wider
% than the ribbon. The order of drawing is the trick---drawknot calls this
% before the ribbons, so the ribbon covers the bead. So the bead's rim shows
% only as two crescents sticking out on either side of the ribbon and a half
% circle past its end, and it looks as if the thread runs over the bead and is
% tied at the end. I also tried the reverse order, with the bead covering the
% thread, but then the inside of the bead and of the ribbon merge into one blob
% and you can't tell where the thread ends.
%
% The circle is drawn whole, so it doesn't matter at which angle it starts. It
% starts at the ribbon corner pl and goes once around---arcpath goes 360 degrees
% when start and end angles are equal---and head, which used to hide the two
% ends, is no longer needed.
def capends =
  bead(tv[0], LA[0]);
  bead(tv[tn-1], LB[ne-1]);
enddef;

def bead(expr v, pl) =
  begingroup
    save r, aa; numeric r, aa;
    r := bulb*hw*uu;
    aa := angle(pl - v);
    fill arcpath(v, r, aa, aa) -- cycle withcolor pulp;
    if wire > 0: drawarc(v, r, aa, aa); fi
  endgroup
enddef;

% Close off the end of the thread with a round cap. It is stroked after all the
% ribbons. Without it the outlines on both sides of the ribbon would stop short
% in the white inside the bead, and the thread would look as if it had come
% undone inside the loop.
%
% The center is the end cell and the radius is the ribbon's half-width, so the
% arc starts at the ribbon's two corners and continues the outlines
% tangentially. It bulges out by only one half-width, so it fits inside the
% bead, whose radius is bulb times that. So there is nothing to fill inside the
% arc---that area was already painted pulp when the bead was laid.
%
% arcpath goes counterclockwise, so which corner it starts from decides inside
% and outside. At the start it must leave from LA to turn outward (-dr), and at
% the end it must leave from RB to turn outward (dr). The other way round, the
% half circle digs into the ribbon.
def captips =
  if wire > 0:
    drawarc(tv[0], hw*uu,
      angle(LA[0] - tv[0]), angle(RA[0] - tv[0]));
    drawarc(tv[tn-1], hw*uu,
      angle(RB[ne-1] - tv[tn-1]), angle(LB[ne-1] - tv[tn-1]));
  fi
enddef;
