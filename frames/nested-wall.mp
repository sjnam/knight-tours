% nested-wall.mp -- Knuth's nested frames as they hang on the wall, drawn in
% MetaPost alone.
%
% This is the second figure of frames.mp (frames-2.pdf) without Go. frames.go
% draws the three tours from the move strings it has just verified against
% Knuth's picture; here they come from ../deco-frame/knight-frame.mp instead,
% which builds 31x31 and 55x55 from the modules and corner knots and copies
% the 7x7 from Knuth's footprints. The 1008 line segments of the three tours
% are exactly those of frames.mp.
%
% Only the blotches on the wall differ. frames.go draws them with Go's random
% numbers and this file with MetaPost's, so the distribution is the same but
% the individual tiles are not.
%
% To build:  mptopdf nested-wall.mp   -> nested-wall-1.pdf
% There are no TeX labels, so it doesn't matter which TeX mptopdf has mpost use.

input ../celtic/ktknot;
input ../deco-frame/knight-frame;

% Both packages use uu as the size of a cell, so setting it once makes them
% share one ruler. Both also put the center of the board at the origin.
numeric u; u := 1.9;   % the unit of frames.mp; a cell is 2u

def midboard(expr n) =
  setboard(n, n);
  blo := blo + ((.5-.5n)*uu, (.5n-.5)*uu);
  bhi := bhi + ((.5-.5n)*uu, (.5n-.5)*uu);
enddef;

def hole(expr n) =
  fill unitsquare shifted (-.5,-.5) scaled (n*uu) withcolor slab;
enddef;

% One wall tile. It has no light outline, unlike the tiles on the frames.
def spot(expr i, j, v) =
  fill tilepath((1-seam)*uu, bevel*uu)
    shifted ((i-.5+.5seam)*uu, (j-.5+.5seam)*uu)
    withcolor (v/255)*white;
enddef;

% The brightness of the wall at each distance from the frames, at the
% percentiles 0.20.40.60.80.100 (the table wallShades of frames.gw).
numeric wsh[][];
wsh1 0:=13; wsh1 1:=22; wsh1 2:=35; wsh1 3:=43; wsh1 4:=48; wsh1 5:=62;
wsh2 0:=12; wsh2 1:=21; wsh2 2:=27; wsh2 3:=33; wsh2 4:=36; wsh2 5:=48;
wsh3 0:=12; wsh3 1:=20; wsh3 2:=24; wsh3 3:=28; wsh3 4:=32; wsh3 5:=46;
wsh4 0:=12; wsh4 1:=20; wsh4 2:=22; wsh4 3:=25; wsh4 4:=29; wsh4 5:=43;
wsh5 0:=11; wsh5 1:=20; wsh5 2:=22; wsh5 3:=24; wsh5 4:=27; wsh5 5:=37;
wsh6 0:=12; wsh6 1:=18; wsh6 2:=21; wsh6 3:=23; wsh6 4:=26; wsh6 5:=35;

% How many cells (i,j) is from the nearest of the three frames; 0 on a frame.
% frames.go finds this by breadth-first search, but the frames are concentric
% square rings, so a formula will do. Outside a ring it is the Manhattan
% distance to its outer square; inside its hole, the steps needed to push the
% larger coordinate out to the ring.
vardef banddist(expr i, j) =
  save d, n, h, in, m, ai, aj; numeric d, h, in, m, ai, aj;
  ai := abs i; aj := abs j; m := max(ai, aj); d := 999;
  for n = 55, 31, 7:
    h := (n-1)/2; in := h - 3;
    if m > h: d := min(d, max(0, ai-h) + max(0, aj-h));
    elseif m > in: d := 0;
    else: d := min(d, in + 1 - m); fi
  endfor
  d
enddef;

% Draw a brightness for distance dd. The polyline through the six percentiles
% serves as the inverse cumulative distribution.
vardef wallshade(expr dd) =
  save d, q, k, f; numeric d, q, k, f;
  d := dd; if d < 1: d := 1; fi if d > 6: d := 6; fi
  q := uniformdeviate 5; k := floor q; if k > 4: k := 4; fi
  f := q - k;
  floor(wsh[d][k]*(1-f) + wsh[d][k+1]*f + .5)
enddef;

beginfig(1);
  walllook; uu := 2u; rim := .05uu; hairw := 2hw*uu; brim := 4;
  midboard(55); backdrop(brim);
  % Tiles only on the cells the frames visit: lay each board whole, then
  % cover its hole again, from the outside in.
  for n = 55, 31, 7: midboard(n); gridboard; hole(n-6); endfor
  % The wall outside the frames. randomseed is fixed so that redrawing gives
  % the same pattern.
  randomseed := 2026;
  for j = -31 upto 31: for i = -31 upto 31:
    if banddist(i, j) > 0: spot(i, j, wallshade(banddist(i, j))); fi
  endfor endfor
  % The three tours in white thread. frame() also fills a background
  % rectangle, which would cover the tiles, so only the stroked components of
  % its picture are kept.
  picture fp;
  fp := image(for n = 55, 31, 7: frame(n, n, hair, slab, hairw); endfor);
  for c within fp: if stroked c: draw c; fi endfor
endfig;

end.
