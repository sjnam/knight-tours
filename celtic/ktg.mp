% ktg.mp -- redraws Knuth's Celtic knight's tours one by one, from two sources:
% the hangings on the wall in his photo https://cs.stanford.edu/~knuth/KTg.jpg,
% and the figures in Chapter 41 of Selected Papers on Fun and Games. The knots
% are woven by ktknot.mp.
%
% To build:  mptopdf ktg.mp   -> ktg.1 ... (EPS),  ktg-1.pdf ... (PDF)
% There are no TeX labels, so it doesn't matter which TeX mptopdf has mpost use.

input ktknot;

% ============================================================================
% Top left --- a 3x16 open tour
% ============================================================================
% In the photo it hangs tall and narrow. A 3xn board has no closed Celtic tours
% at all, only open ones, and George Jelliss worked out their form in 1993. The
% two endpoints must lie in the top or bottom row, one in the second column from
% the left and the other in the second column from the right. So n is even.
% After n=8 the smallest possible board is n=16, which admits ten geometrically
% distinct tours, four of them symmetric. (Selected Papers on Fun and Games,
% page 508.)
%
% I enumerated all ten and compared them with the photo to pick this one. It is
% symmetric under 180-degree rotation, and as always with the symmetry of an open
% tour, it is of Bergholt's kind, reversing the direction of the path.
%
% It is written upright, as it hangs. x is the column, y the row, and rows grow
% downward.

def tour_lft_top =
  newtour;
  K(0,1);  K(2,0);  K(1,2);  K(0,0);  K(2,1);  K(1,3);  K(2,5);  K(0,4);
  K(1,6);  K(2,4);  K(0,5);  K(1,7);  K(2,9);  K(0,8);  K(1,10); K(2,12);
  K(1,14); K(0,12); K(2,13); K(1,15); K(0,13); K(1,11); K(0,9);  K(2,8);
  K(0,7);  K(2,6);  K(1,4);  K(2,2);  K(1,0);  K(0,2);  K(2,3);  K(1,1);
  K(0,3);  K(1,5);  K(2,7);  K(0,6);  K(1,8);  K(2,10); K(0,11); K(1,9);
  K(2,11); K(0,10); K(1,12); K(0,14); K(2,15); K(1,13); K(0,15); K(2,14);
enddef;

% As it hangs on the wall: a tile grid on black, with white cord on top.
beginfig(1);
  walllook; uu := 22bp;
  tour_lft_top;
  showknot(false, true, true);
endfig;

% As printed in the book: white paper with only a thin outline.
beginfig(2);
  paperlook; uu := 22bp;
  tour_lft_top;
  showknot(false, true, false);
endfig;

% Laid on its side, as on page 508 of the book.
beginfig(3);
  paperlook; uu := 22bp;
  tour_lft_top;
  showknot(false, false, false);
endfig;

% On its side with the grid too, to see that the grid turns with the figure.
beginfig(4);
  paperlook; uu := 22bp;
  tour_lft_top;
  showknot(false, false, true);
endfig;

% ============================================================================
% Figure 20, page 503 --- three closed 5x10 tours
% ============================================================================
% A knight's cycle can be symmetric in only three ways, and on the 5x10 board all
% three can be realized by Celtic tours. Figure 20 is Knuth's display of the
% three side by side. How they differ shows up when each cell is numbered by the
% step at which it is visited. The edges written here are copied straight from
% those numbered boards (page 503).
%
%   (a) Rotation.  Two cells facing each other across the center always differ
%                  by 25 in number, that is, half the number of steps.
%   (b) Bergholt.  Two facing cells always add up to 49. Not the difference but
%                  the sum! Turned 180 degrees the figure is unchanged, but the
%                  direction of travel is reversed. This is the symmetry Ernest
%                  Bergholt described in a 1917 letter to Rouse Ball.
%   (c) Reflection. Not a rotation but a reflection in the horizontal axis. Two
%                  cells facing each other above and below differ by 25. It is
%                  the rarest of the three.
%
% All three are closed cycles, so the first argument of showknot is true. I have
% checked that the transcription is right: all fifty steps are knight's moves,
% the last returns to the first cell, and none of the three contains a single
% triangle of area 1/120 of a cell---the triangle that breaks Celticity. They
% have 66, 65 and 73 crossings, respectively.

def tour_figa =
  newtour;
  K(0,0); K(2,1); K(4,0); K(3,2); K(4,4); K(2,5); K(0,6); K(2,7);
  K(0,8); K(2,9); K(4,8); K(3,6); K(1,5); K(0,3); K(1,1); K(3,0);
  K(4,2); K(2,3); K(0,4); K(1,6); K(3,5); K(4,7); K(3,9); K(1,8);
  K(3,7); K(4,9); K(2,8); K(0,9); K(1,7); K(0,5); K(2,4); K(4,3);
  K(2,2); K(4,1); K(2,0); K(0,1); K(1,3); K(3,4); K(4,6); K(3,8);
  K(1,9); K(0,7); K(2,6); K(4,5); K(3,3); K(1,4); K(0,2); K(1,0);
  K(3,1); K(1,2);
enddef;

def tour_figb =
  newtour;
  K(1,4); K(0,2); K(1,0); K(3,1); K(1,2); K(0,0); K(2,1); K(4,0);
  K(3,2); K(1,1); K(3,0); K(4,2); K(2,3); K(4,4); K(3,6); K(4,8);
  K(2,9); K(0,8); K(1,6); K(0,4); K(2,5); K(0,6); K(2,7); K(4,6);
  K(3,4); K(1,5); K(0,3); K(2,2); K(4,3); K(2,4); K(4,5); K(3,3);
  K(4,1); K(2,0); K(0,1); K(1,3); K(0,5); K(2,6); K(0,7); K(1,9);
  K(3,8); K(1,7); K(0,9); K(2,8); K(4,9); K(3,7); K(1,8); K(3,9);
  K(4,7); K(3,5);
enddef;

def tour_figc =
  newtour;
  K(0,0); K(2,1); K(4,0); K(3,2); K(1,3); K(0,1); K(2,0); K(4,1);
  K(3,3); K(4,5); K(2,4); K(0,3); K(1,5); K(0,7); K(1,9); K(3,8);
  K(4,6); K(2,7); K(3,5); K(4,7); K(3,9); K(1,8); K(2,6); K(0,5);
  K(1,7); K(0,9); K(2,8); K(4,9); K(3,7); K(1,6); K(0,8); K(2,9);
  K(4,8); K(3,6); K(4,4); K(2,5); K(0,6); K(1,4); K(0,2); K(1,0);
  K(3,1); K(4,3); K(2,2); K(3,4); K(4,2); K(3,0); K(1,1); K(2,3);
  K(0,4); K(1,2);
enddef;

beginfig(5); paperlook; uu := 24bp; tour_figa; showknot(true, true, false); endfig;
beginfig(6); paperlook; uu := 24bp; tour_figb; showknot(true, true, false); endfig;
beginfig(7); paperlook; uu := 24bp; tour_figc; showknot(true, true, false); endfig;

% The three side by side, as in the book. All three boards are the same, so
% measuring the width of the first is enough.
def fig_twenty =
  save ga, gb, gc, wd;
  picture ga, gb, gc; numeric wd;
  tour_figa; ga := image(showknot(true, true, grid));
  tour_figb; gb := image(showknot(true, true, grid));
  tour_figc; gc := image(showknot(true, true, grid));
  wd := xpart urcorner ga - xpart llcorner ga + uu;
  draw ga;  draw gb shifted (wd, 0);  draw gc shifted (2wd, 0);
enddef;

beginfig(8); paperlook; uu := 24bp; boolean grid; grid := false; fig_twenty; endfig;
beginfig(9); walllook;  uu := 24bp; boolean grid; grid := true;  fig_twenty; endfig;

% ============================================================================
% Top right --- a closed 6x6 tour. It is also Figure 5 on page 492
% ============================================================================
% This is the cycle on the next-to-last page of Euler's knight's tour paper,
% "Solution d'une question curieuse qui ne paroit soumise a aucune analyse",
% published in Berlin in 1759. So it is the first Celtic tour ever printed,
% though of course Euler didn't know it was Celtic. He did note that it comes
% back to itself when turned 180 degrees.
%
% There are 1245 knight's cycles on 6x6, of which exactly two are Celtic, and
% this is the one that is symmetric. I counted them too---searching all 6x6
% cycles that contain no triangle of area 1/120 of a cell really did turn up
% two, and the one with 180-degree symmetry was this one. The hanging in the
% photo is this very cycle.
%
% There are no Celtic tours at all on rectangular boards smaller than 36 cells,
% so this is one of the smallest possible examples.

def tour_euler =
  newtour;
  K(5,5); K(3,4); K(1,5); K(0,3); K(2,2); K(0,1);
  K(2,0); K(4,1); K(5,3); K(4,5); K(2,4); K(0,5);
  K(1,3); K(3,2); K(4,4); K(2,5); K(0,4); K(1,2);
  K(0,0); K(2,1); K(4,0); K(5,2); K(3,3); K(5,4);
  K(3,5); K(1,4); K(0,2); K(1,0); K(3,1); K(5,0);
  K(4,2); K(2,3); K(1,1); K(3,0); K(5,1); K(4,3);
enddef;

% As it hangs on the wall.
beginfig(10);
  walllook; uu := 26bp; tilephase := 1;   % upper-left cell is light here
  tour_euler;
  showknot(true, true, true);
endfig;

% The same cycle with thin cord and thick cord side by side, as in Figure 5 of
% the book. It is just what Knuth says in Chapter 41---a Celtic tour contains no
% narrow triangles, so the cord can be made thick. The thin cord is 0.08 of a
% cell wide, the thick one 0.11.
beginfig(11);
  save gn, gw, wd; picture gn, gw; numeric wd;
  uu := 26bp;
  paperlook;             tour_euler; gn := image(showknot(true, true, false));
  paperlook; hw := .055; tour_euler; gw := image(showknot(true, true, false));
  wd := xpart urcorner gn - xpart llcorner gn + uu;
  draw gn;  draw gw shifted (wd, 0);
endfig;

% ============================================================================
% Second on the right --- a closed 8x8 tour. Also the lower right of Figure 6,
% page 493
% ============================================================================
% One of the fifty or so that Jelliss found before Christmas 1992. Knuth singles
% it out in Chapter 41 because it meets itself only seventy-six times. Jelliss
% put it forward as a candidate for "the eight-by-eight knight's cycle with the
% fewest crossings when drawn in the plane". (Later Knuth went through all
% 608,233 cycles with 180-degree symmetry and found nine Celtic ones with 74,
% and showed that if Celticity is not required there is one with 70. Pages
% 493-494.)
%
% The way it was made is amusing: it is said to have been obtained from the
% 90-degree symmetric pattern of Figure 7 by changing just four edges.
%
% The cycle in the photo is indeed that one. All sixty-four cells have degree 2
% in a single cycle, it has 180-degree symmetry, and it has exactly 76
% crossings. It has no triangle of type 1, the kind that breaks Celticity, and
% sixteen of type 2.

def tour_jelliss =
  newtour;
  K(0,0); K(1,2); K(0,4); K(2,5); K(0,6); K(2,7); K(4,6); K(5,4);
  K(6,6); K(7,4); K(6,2); K(7,0); K(5,1); K(3,0); K(2,2); K(1,0);
  K(0,2); K(1,4); K(3,5); K(1,6); K(3,7); K(4,5); K(5,7); K(7,6);
  K(6,4); K(4,3); K(2,4); K(0,5); K(1,7); K(3,6); K(4,4); K(5,6);
  K(7,7); K(6,5); K(7,3); K(5,2); K(7,1); K(5,0); K(3,1); K(2,3);
  K(1,1); K(0,3); K(1,5); K(0,7); K(2,6); K(4,7); K(5,5); K(6,7);
  K(7,5); K(6,3); K(4,2); K(6,1); K(4,0); K(3,2); K(2,0); K(0,1);
  K(1,3); K(3,4); K(5,3); K(7,2); K(6,0); K(4,1); K(3,3); K(2,1);
enddef;

% As it hangs on the wall.
beginfig(12);
  walllook; uu := 26bp; tilephase := 1;
  tour_jelliss;
  showknot(true, true, true);
endfig;

% As printed in the book.
beginfig(13);
  paperlook; uu := 26bp;
  tour_jelliss;
  showknot(true, true, false);
endfig;

% ============================================================================
% Third on the right --- a closed 8x8 tour. Also Figure 19(a), page 502
% ============================================================================
% Knuth put this forward as "the most Celtic tour". Page 502 gives three
% reasons, and this cycle has all three.
%
%   1. It has only eight triangles of type 2, the fewest possible when type 1
%      is forbidden. (Jelliss showed in 1992 that an eight-by-eight knight's
%      cycle has at least one type-2 triangle in each quadrant. Page 500.)
%   2. Of the four kinds of crossing, those that cut in the ratio 1:2---the
%      shallow crossings where two moves meet at 36.87 degrees, arising at
%      positions 3 and 7 of Figure 11 on page 497---number only four. That is
%      the fewest of any knight's tour.
%   3. It has 180-degree symmetry.
%
% Counting them, the eighty-four crossings split as follows: 34 at right angles
% (cut ratios 1:4 and 2:3), 30 at 1:3, 16 at 1:1, and exactly four at 1:2.

def tour_most_celtic =
  newtour;
  K(0,0); K(1,2); K(0,4); K(2,3); K(1,1); K(3,0); K(2,2); K(3,4);
  K(1,3); K(0,1); K(2,0); K(4,1); K(6,0); K(7,2); K(5,1); K(7,0);
  K(6,2); K(7,4); K(5,3); K(3,2); K(4,4); K(2,5); K(3,7); K(1,6);
  K(3,5); K(1,4); K(0,6); K(2,7); K(4,6); K(6,7); K(7,5); K(5,6);
  K(7,7); K(6,5); K(7,3); K(5,4); K(6,6); K(4,7); K(5,5); K(4,3);
  K(6,4); K(7,6); K(5,7); K(3,6); K(1,7); K(0,5); K(2,6); K(0,7);
  K(1,5); K(0,3); K(2,4); K(4,5); K(3,3); K(5,2); K(4,0); K(6,1);
  K(4,2); K(6,3); K(7,1); K(5,0); K(3,1); K(1,0); K(0,2); K(2,1);
enddef;

% As it hangs on the wall.
beginfig(14);
  walllook; uu := 26bp; tilephase := 1;
  tour_most_celtic;
  showknot(true, true, true);
endfig;

% As printed in the book.
beginfig(15);
  paperlook; uu := 26bp;
  tour_most_celtic;
  showknot(true, true, false);
endfig;

% ============================================================================
% Fourth on the right --- a closed 8x8 tour. Also Figure 19(b), page 502
% ============================================================================
% This cycle has what Knuth calls "a remarkable property": sixty of its
% sixty-four moves take part in x-shaped crossings, that is, crossings where two
% moves cut through each other's midpoints at 53.13 degrees, arising at position
% 5 of Figure 11 on page 497. He wrote that it is probably the only tour like
% this, Celtic or not.
%
% Counting, it is indeed sixty. The hundred crossings split like this---28 at
% right angles, 26 with cut ratio 1:3, 16 at 1:2, and 30 x-shaped ones at 1:1.
% The moves taking part in those thirty number sixty. There are twenty-eight
% triangles of type 2, and no symmetry.

def tour_many_ex =
  newtour;
  K(0,0); K(1,2); K(3,1); K(1,0); K(0,2); K(2,3); K(1,5); K(0,7);
  K(2,6); K(4,7); K(6,6); K(7,4); K(5,5); K(3,4); K(2,2); K(0,3);
  K(1,1); K(3,0); K(4,2); K(6,1); K(7,3); K(5,2); K(6,0); K(7,2);
  K(5,3); K(4,1); K(2,0); K(0,1); K(1,3); K(2,5); K(0,4); K(1,6);
  K(3,7); K(5,6); K(7,7); K(6,5); K(4,4); K(6,3); K(7,1); K(5,0);
  K(6,2); K(7,0); K(5,1); K(4,3); K(3,5); K(5,4); K(7,5); K(6,7);
  K(4,6); K(2,7); K(0,6); K(1,4); K(3,3); K(4,5); K(6,4); K(7,6);
  K(5,7); K(3,6); K(1,7); K(0,5); K(2,4); K(3,2); K(4,0); K(2,1);
enddef;

% As it hangs on the wall.
beginfig(16);
  walllook; uu := 26bp; tilephase := 1;
  tour_many_ex;
  showknot(true, true, true);
endfig;

% As printed in the book.
beginfig(17);
  paperlook; uu := 26bp;
  tour_many_ex;
  showknot(true, true, false);
endfig;

% ============================================================================
% Fifth on the right --- a closed 8x8 tour. Also the right of Figure 10,
% page 496
% ============================================================================
% Knuth adapted the technique of "dancing links" to the search for constrained
% Hamiltonian cycles, writing an algorithm more than 600 times faster than the
% backtracking he used in 1992. With it he went through all 18,941,491 Celtic
% 8x8 tours and picked out those with the fewest and the most crossings. There
% are two paths with 72, and just this one with 108. This is that one.
%
% Counting, it does have 108 crossings: 34 at right angles, 22 with cut ratio
% 1:3, 24 at 1:2, and 28 x-shaped ones at 1:1. There are thirty-four triangles of
% type 2, and it has 180-degree symmetry.

def tour_max_cross =
  newtour;
  K(0,0); K(1,2); K(0,4); K(1,6); K(3,7); K(2,5); K(1,3); K(0,1);
  K(2,0); K(3,2); K(5,1); K(7,0); K(6,2); K(5,4); K(3,5); K(2,7);
  K(0,6); K(1,4); K(0,2); K(1,0); K(3,1); K(4,3); K(2,2); K(3,0);
  K(1,1); K(0,3); K(2,4); K(0,5); K(1,7); K(3,6); K(4,4); K(5,6);
  K(7,7); K(6,5); K(7,3); K(6,1); K(4,0); K(5,2); K(6,4); K(7,6);
  K(5,7); K(4,5); K(2,6); K(0,7); K(1,5); K(2,3); K(4,2); K(5,0);
  K(7,1); K(6,3); K(7,5); K(6,7); K(4,6); K(3,4); K(5,5); K(4,7);
  K(6,6); K(7,4); K(5,3); K(7,2); K(6,0); K(4,1); K(3,3); K(2,1);
enddef;

% As it hangs on the wall.
beginfig(18);
  walllook; uu := 26bp; tilephase := 1;
  tour_max_cross;
  showknot(true, true, true);
endfig;

% As printed in the book.
beginfig(19);
  paperlook; uu := 26bp;
  tour_max_cross;
  showknot(true, true, false);
endfig;

% ============================================================================
% Bottom right --- a closed 10x10 tour with fourfold symmetry
% ============================================================================
% Knuth's caption for the photo says: "Finally, the 10x10 Celtic tour at the
% lower right exhibits fourfold symmetry under rotation by 90 degrees."
%
% Its hundred edges bear this out. Turned by 90, 180 or 270 degrees, the hundred
% edges come back to themselves without a single mismatch. There is no
% reflective symmetry---in a mirror only twenty-four edges coincide. Fourfold
% symmetry of this kind is possible only on a (4k+2)x(4k+2) board, and
% 10 = 4*2+2. On the eight-by-eight board it can never be done.
%
% There are 116 crossings: 36 at right angles, 36 with cut ratio 1:3, 16 at
% 1:2, and 28 x-shaped. With no triangles of type 1 and twenty-four of type 2,
% it is indeed Celtic.
%
% It belongs to the family of "10 x 10 knight's tours with quaternary symmetry"
% that Jelliss published in The Games and Puzzles Journal, vol. 2, no. 16 (May
% 1999), pages 286-287, but it is a different tour from the 10x10 at the upper
% right of Figure 6 on page 493. Overlaying them shows it at once---the book's
% has a pinwheel turning at its center, while this one is crossed by a big X.
% Trying all eight reflections and rotations, they still don't match. Knuth hung
% a different one on his wall.

def tour_quaternary =
  newtour;
  K(0,0); K(1,2); K(2,0); K(0,1); K(1,3); K(3,4); K(5,5); K(6,7);
  K(5,9); K(4,7); K(3,5); K(1,4); K(0,2); K(1,0); K(2,2); K(3,0);
  K(4,2); K(5,0); K(3,1); K(2,3); K(1,1); K(0,3); K(1,5); K(3,6);
  K(1,7); K(0,9); K(2,8); K(0,7); K(1,9); K(3,8); K(4,6); K(5,4);
  K(7,3); K(9,4); K(7,5); K(5,6); K(4,8); K(2,9); K(0,8); K(2,7);
  K(0,6); K(2,5); K(0,4); K(1,6); K(3,7); K(1,8); K(3,9); K(5,8);
  K(6,6); K(7,8); K(9,9); K(8,7); K(7,9); K(9,8); K(8,6); K(6,5);
  K(4,4); K(3,2); K(4,0); K(5,2); K(6,4); K(8,5); K(9,7); K(8,9);
  K(7,7); K(6,9); K(5,7); K(4,9); K(6,8); K(7,6); K(8,8); K(9,6);
  K(8,4); K(6,3); K(8,2); K(9,0); K(7,1); K(9,2); K(8,0); K(6,1);
  K(5,3); K(4,5); K(2,6); K(0,5); K(2,4); K(4,3); K(5,1); K(7,0);
  K(9,1); K(7,2); K(9,3); K(7,4); K(9,5); K(8,3); K(6,2); K(8,1);
  K(6,0); K(4,1); K(3,3); K(2,1);
enddef;

% As it hangs on the wall.
beginfig(20);
  walllook; uu := 24bp; tilephase := 1;
  tour_quaternary;
  showknot(true, true, true);
endfig;

% As printed in the book.
beginfig(21);
  paperlook; uu := 24bp;
  tour_quaternary;
  showknot(true, true, false);
endfig;

% ============================================================================
% The gallery wall --- imitating the whole of KTg.jpg
% ============================================================================
% The ten tours drawn so far are gathered on one wall, just as they hang in the
% photo. All ten hangings are aligned cell by cell with the tile grid of the
% wall: hangings of different widths share one grid.
%
% The three 5x10s in the left column are the three of Figure 20 on page 503,
% but on the wall they hang in a different order from the book: (b)-(a)-(c)
% from the top. figb's symmetry is a 180-degree rotation, so it is unchanged
% when turned over, and figc is unchanged when flipped top to bottom.
%
% The phase of the checkerboard pattern differs from hanging to hanging. In nine
% of the ten the upper-left cell is light; only the 3x16 at the top is dark. If
% the grid belonged to the wall, the parity of (X+Y) would be consistent, but it
% isn't. Presumably the tiles belong not to the wall but to each hanging.

numeric wallcols; wallcols := 18;   % size of the wall (in cells)
numeric wallrows; wallrows := 56;

% Record the range of cells each hanging occupies. It is used to avoid them when
% scattering blotches, and to measure how many cells away a hanging is.
numeric np; np := 0;
numeric px[], py[], qx[], qy[];
def claim(expr X, Y, nc, nr) =
  px[np] := X; py[np] := Y; qx[np] := X + nc - 1; qy[np] := Y + nr - 1;
  np := np + 1;
enddef;

% How many cells cell (x,y) is from the nearest hanging. There are no obstacles,
% so instead of a breadth-first search, the Manhattan distance to the rectangles
% is enough. It is 0 on a hanging.
vardef celldist(expr x, y) =
  save d, m, k; numeric d, m, k;
  d := 999;
  for k = 0 upto np-1:
    m := max(0, px[k]-x) + max(0, x-qx[k]) + max(0, py[k]-y) + max(0, y-qy[k]);
    if m < d: d := m; fi
  endfor
  d
enddef;

% The brightness of the blotches on the wall. In the photo the wall is brighter
% the closer it is to a hanging---the light on the hangings spills around them.
% So each distance has its own distribution of brightness, recorded at the
% percentiles 0.20.40.60.80.100. When drawing, the polyline through those six
% points serves as the inverse cumulative distribution, filling in between
% evenly.
numeric wsh[][];
numeric blockq;   % the quantile shared by one block
def wallshades =
  wsh[1][0] := 12; wsh[1][1] := 22; wsh[1][2] := 29;
  wsh[1][3] := 38; wsh[1][4] := 42; wsh[1][5] := 48;
  wsh[2][0] := 12; wsh[2][1] := 22; wsh[2][2] := 27;
  wsh[2][3] := 30; wsh[2][4] := 34; wsh[2][5] := 43;
  wsh[3][0] := 11; wsh[3][1] := 18; wsh[3][2] := 22;
  wsh[3][3] := 24; wsh[3][4] := 30; wsh[3][5] := 37;
  wsh[4][0] := 15; wsh[4][1] := 19; wsh[4][2] := 20;
  wsh[4][3] := 22; wsh[4][4] := 26; wsh[4][5] := 35;
  wsh[5][0] := 12; wsh[5][1] := 12; wsh[5][2] := 12;
  wsh[5][3] := 15; wsh[5][4] := 20; wsh[5][5] := 20;
enddef;

% The blotches don't vary cell by cell but clump in 2x2 blocks. Yet the four in
% a block are not identical either: they share a base value but each wobbles a
% little.
%
% So each block draws one quantile u that its four cells share, and each cell
% looks up the brightness of that quantile at its own distance, then adds a
% small jitter. That way cells near a hanging are brighter and the four still
% look like one clump. Simply sharing the base value would make far cells
% brighter too whenever a block straddles the edge of a hanging.
vardef wallshade(expr d, u) =
  save k, f, dd, q; numeric k, f, dd, q;
  dd := d; if dd < 1: dd := 1; fi if dd > 5: dd := 5; fi
  q := u*5;
  k := floor q; if k > 4: k := 4; fi
  f := q - k;
  (wsh[dd][k]*(1-f) + wsh[dd][k+1]*f + (uniformdeviate 10) - 5)/255
enddef;

% One wall tile. Unlike the tiles on a hanging it has no light outline---that is
% how the photo looks. Its position is taken exactly as gridboard lays tiles on a
% board, so inside and outside lie on one grid.
def spot(expr i, j, v) =
  fill tilepath((1-seam)*uu, bevel*uu)
    shifted ((i - .5(1-seam))*uu, (-j - .5(1-seam))*uu)
    withcolor v*white;
enddef;

% Hang one hanging at cell (X,Y) of the wall. Unlike showknot it lays no
% background---the wall lays the background just once, as a whole. The trick is
% to capture grid and knot as one picture and then move it.
def hangknot(expr closed, X, Y, ph) =
  begingroup
    save pp; picture pp;
    tilephase := ph;
    pp := image(measureboard; gridboard; drawknot(closed););
    draw pp shifted (X*uu, -Y*uu);
  endgroup
enddef;

% The drawing order is wall background, blotches, then the ten hangings. The
% blotches skip the cells covered by hangings, so nothing overlaps. randomseed is
% fixed so that redrawing gives the same pattern.
beginfig(22);
  walllook; uu := 12bp; rim := .03uu;
  randomseed := 2604;
  wallshades;

  np := 0;
  claim(3,1,3,16);  claim(1,18,5,10); claim(1,31,5,10); claim(1,44,5,10);
  claim(7,1,6,6);   claim(7,8,8,8);   claim(7,17,8,8);
  claim(7,26,8,8);  claim(7,35,8,8);  claim(7,44,10,10);

  fill (-.5uu, .5uu) -- ((wallcols - .5)*uu, .5uu)
    -- ((wallcols - .5)*uu, (.5 - wallrows)*uu) -- (-.5uu, (.5 - wallrows)*uu)
    -- cycle withcolor slab;
  for bi = 0 step 2 until wallcols-1:
    for bj = -1 step 2 until wallrows-1:
      blockq := uniformdeviate 1;
      for i = bi upto min(bi+1, wallcols-1):
        for j = max(bj,0) upto min(bj+1, wallrows-1):
          if celldist(i,j) > 0: spot(i, j, wallshade(celldist(i,j), blockq)); fi
        endfor
      endfor
    endfor
  endfor

  tour_lft_top;      hangknot(false, 3, 1,  0);
  tour_figb;         hangknot(true,  1, 18, 1);
  tour_figa;         hangknot(true,  1, 31, 1);
  tour_figc;         hangknot(true,  1, 44, 1);
  tour_euler;        hangknot(true,  7, 1,  1);
  tour_jelliss;      hangknot(true,  7, 8,  1);
  tour_most_celtic;  hangknot(true,  7, 17, 1);
  tour_many_ex;      hangknot(true,  7, 26, 1);
  tour_max_cross;    hangknot(true,  7, 35, 1);
  tour_quaternary;   hangknot(true,  7, 44, 1);
endfig;

end.
