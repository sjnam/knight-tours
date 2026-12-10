% noncross.mp -- the noncrossing cycles hanging on the 4th floor of Knuth's
% knight's tour gallery.
%
% The 4th floor is the floor of knight's cycles that never cross their own path.
% Such a cycle can't cover the whole board, so the question is how much it can
% cover. The full story is in Chapter 40 of Selected Papers on Fun and Games.
% This file draws all three hangings there.
%
%   showcycle(n, grid)        KTc.jpg  one cycle through a 58x58 board (Merson)
%   showmodules(m, k, grid)   KTe.jpg  small cycles of fourteen, laid repeatedly
%   showsmall(k, grid)        KTd.jpg  optimal cycles on eight boards, 3x10 .. 10x10
%   showallsmall(grid)                 those eight laid out as in the photo
%
%   input noncross;
%   beginfig(1); paperlook; uu := 6; showcycle(58, false); endfig;
%
% n must leave a remainder of 2 when divided by 8 and be at least 18: that is,
% 18, 26, 34, 42, 50, 58, 66, ... The cycle covers n^2-7n+24 cells. For n=58
% that is 2982, matching the number Knuth recorded.
%
% To build:  mptopdf noncross.mp   -> noncross.1 ... (EPS),  noncross-1.pdf ... (PDF)
% There are no TeX labels, so it doesn't matter which TeX mptopdf has mpost use.
%
% ============================================================================
% The interior takes one line
% ============================================================================
% Once the cycle was transcribed, the interior pattern turned out to be
% astonishingly simple. It is invariant under the translations (1,1) and
% (1,-1)---the lattice they generate splits the board into two classes by
% parity---so cells have only two local configurations, by the parity of r+c.
% Counting confirmed it. The rule is just this.
%
%   From every cell with r+c even, connect to (r+1,c+2) and (r+2,c+1).
%
% Cells with r+c odd connect the opposite way, which is the same edges seen from
% the other end. Laid over the whole board, this rule disagrees with Knuth's
% picture nowhere in the interior.
%
% It is fun to follow what the rule builds. From an even cell v, go (1,2), come
% back (-2,-1), go (1,2) again, and so on: a sawtooth advancing by (-1,1) each
% period. That is, a zigzag band marching up and to the right along an
% antidiagonal. It is the pattern that catches the eye in the photo. Each band
% lives on the two antidiagonals r+c=s and s+3, one for each even s. The rule
% has nothing to do with the size, so it is laid the same for every n.
%
% ============================================================================
% The hard part is the border
% ============================================================================
% On an infinite board the bands would march on forever, but the board is
% finite, so each band needs both ends finished off, and the finishing must
% thread all the bands into one cycle with no crossings. That is where Merson's
% skill lies. The edges that depart from the rule all lie within four layers of
% the edge of the board.
%
% Measuring those departures side by side, they turned out to have period eight
% along each side, with only a few cells at either end outside the period as
% end caps. The caps differ in length from side to side---4 cells at both ends
% of the top side, 4 and 5 on the bottom, 4 and 2 on the left, 7 and 2 on the
% right. This asymmetry was a surprise, but in fact the cycle is symmetric under
% reflection in the main diagonal only in its interior; at the border, the caps
% of the top side and the left side are clearly different.
%
% That opens the way to changing the size. View a side as front cap + several
% copies of the period + back cap, and stretch or shrink the periods. The period
% is eight, so n must leave remainder 2 mod 8 for things to mesh, and at least
% 18 for the two caps not to overlap. I built the twelve sizes from 18 to 106 and
% checked them: each was a single noncrossing cycle.
%
% ============================================================================
% Checks
% ============================================================================
% I checked the transcribed cycle again from scratch.
%
%   1. All 2982 edges are knight's moves and lie on the board.
%   2. All 2982 cells have degree 2, and the tour through them has length
%      2982---there is a single cycle.
%   3. No pair of edges crosses. That is the very definition of this floor.
%   4. Deep in the interior, no edge departs from the rule.
%
% The final confirmation is that 2982 is the same number Knuth recorded.

% The background and line colors are borrowed from the Celtic package. Only four
% things are used---the two looks, setboard to fix the board, and backdrop and
% gridboard to lay the background. The knot-weaving part is not used: a
% noncrossing cycle never goes over or under, so a single thin line will do.
input ../celtic/ktknot;

numeric uu; uu := 6;    % the size of one cell
numeric nn;             % the size of the board, set by showcycle.

vardef md(expr a, b) = a - b*floor(a/b) enddef;

% An edge is written (r,c,k), with k in 0..3 standing for (1,2), (2,1), (1,-2),
% (2,-1). All four go toward larger rows, so each edge is written exactly once,
% from its end with the smaller row.
numeric dkr[], dkc[];
  dkr[0] := 1; dkc[0] :=  2;
  dkr[1] := 2; dkc[1] :=  1;
  dkr[2] := 1; dkc[2] := -2;
  dkr[3] := 2; dkc[3] := -1;

boolean on[][][];

def setedge(expr r, c, k, v) =
  if (r >= 0) and (c >= 0) and (r < nn) and (c < nn)
     and (r + dkr[k] >= 0) and (c + dkc[k] >= 0)
     and (r + dkr[k] < nn) and (c + dkc[k] < nn):
    on[r][c][k] := v;
  fi
enddef;

% ----- The interior rule ---------------------------------------------------
def layrule =
  for r = 0 upto nn-1: for c = 0 upto nn-1:
    if not odd (r + c): setedge(r, c, 0, true); setedge(r, c, 1, true); fi
  endfor endfor
enddef;

% ----- The border tables ---------------------------------------------------
% The four sides are numbered 0=top, 1=bottom, 2=left, 3=right. bst and bcn
% tell, for each (side,position), where in the table its lines start and how
% many there are; each line records one piece of pattern in ekd (0 removes, 1
% adds), edr, edc and edk. The position is the coordinate along the side.
numeric bst[][], bcn[][], ekd[], edr[], edc[], edk[], en;
en := 0;
def B(expr s, p, i, n) = bst[s][p] := i; bcn[s][p] := n; enddef;
def E(expr t, r, c, k) =
  ekd[en] := t; edr[en] := r; edc[en] := c; edk[en] := k; en := en + 1;
enddef;

  B(0,0,0,1); B(0,1,1,5); B(0,2,6,6); B(0,3,12,4);
  B(0,4,16,4); B(0,5,20,5); B(0,6,25,6); B(0,7,31,2);
  B(0,8,33,3); B(0,9,36,4); B(0,10,40,2); B(0,11,42,2);
  B(0,12,44,4); B(0,13,48,5); B(0,14,53,6); B(0,15,59,2);
  B(0,16,61,3); B(0,17,64,4); B(0,18,68,2); B(0,19,70,2);
  B(0,20,72,4); B(0,21,76,5); B(0,22,81,6); B(0,23,87,2);
  B(0,24,89,3); B(0,25,92,4); B(0,26,96,2); B(0,27,98,2);
  B(0,28,100,4); B(0,29,104,5); B(0,30,109,6); B(0,31,115,2);
  B(0,32,117,3); B(0,33,120,4); B(0,34,124,2); B(0,35,126,2);
  B(0,36,128,4); B(0,37,132,5); B(0,38,137,6); B(0,39,143,2);
  B(0,40,145,3); B(0,41,148,4); B(0,42,152,2); B(0,43,154,2);
  B(0,44,156,4); B(0,45,160,5); B(0,46,165,6); B(0,47,171,2);
  B(0,48,173,3); B(0,49,176,4); B(0,50,180,2); B(0,51,182,2);
  B(0,52,184,4); B(0,53,188,5); B(0,54,193,8); B(0,55,201,7);
  B(0,56,208,3); B(0,57,211,0); B(1,0,211,7); B(1,1,218,1);
  B(1,2,219,0); B(1,3,219,0); B(1,4,219,1); B(1,5,220,0);
  B(1,6,220,2); B(1,7,222,2); B(1,8,224,0); B(1,9,224,3);
  B(1,10,227,4); B(1,11,231,4); B(1,12,235,1); B(1,13,236,0);
  B(1,14,236,2); B(1,15,238,2); B(1,16,240,0); B(1,17,240,3);
  B(1,18,243,4); B(1,19,247,4); B(1,20,251,1); B(1,21,252,0);
  B(1,22,252,2); B(1,23,254,2); B(1,24,256,0); B(1,25,256,3);
  B(1,26,259,4); B(1,27,263,4); B(1,28,267,1); B(1,29,268,0);
  B(1,30,268,2); B(1,31,270,2); B(1,32,272,0); B(1,33,272,3);
  B(1,34,275,4); B(1,35,279,4); B(1,36,283,1); B(1,37,284,0);
  B(1,38,284,2); B(1,39,286,2); B(1,40,288,0); B(1,41,288,3);
  B(1,42,291,4); B(1,43,295,4); B(1,44,299,1); B(1,45,300,0);
  B(1,46,300,2); B(1,47,302,2); B(1,48,304,0); B(1,49,304,3);
  B(1,50,307,4); B(1,51,311,4); B(1,52,315,1); B(1,53,316,2);
  B(1,54,318,9); B(1,55,327,5); B(1,56,332,2); B(1,57,334,0);
  B(2,0,334,5); B(2,1,339,7); B(2,2,346,2); B(2,3,348,2);
  B(2,4,350,3); B(2,5,353,0); B(2,6,353,1); B(2,7,354,2);
  B(2,8,356,4); B(2,9,360,4); B(2,10,364,1); B(2,11,365,1);
  B(2,12,366,3); B(2,13,369,0); B(2,14,369,1); B(2,15,370,2);
  B(2,16,372,4); B(2,17,376,4); B(2,18,380,1); B(2,19,381,1);
  B(2,20,382,3); B(2,21,385,0); B(2,22,385,1); B(2,23,386,2);
  B(2,24,388,4); B(2,25,392,4); B(2,26,396,1); B(2,27,397,1);
  B(2,28,398,3); B(2,29,401,0); B(2,30,401,1); B(2,31,402,2);
  B(2,32,404,4); B(2,33,408,4); B(2,34,412,1); B(2,35,413,1);
  B(2,36,414,3); B(2,37,417,0); B(2,38,417,1); B(2,39,418,2);
  B(2,40,420,4); B(2,41,424,4); B(2,42,428,1); B(2,43,429,1);
  B(2,44,430,3); B(2,45,433,0); B(2,46,433,1); B(2,47,434,2);
  B(2,48,436,4); B(2,49,440,4); B(2,50,444,1); B(2,51,445,1);
  B(2,52,446,3); B(2,53,449,0); B(2,54,449,1); B(2,55,450,2);
  B(2,56,452,2); B(2,57,454,0); B(3,0,454,7); B(3,1,461,8);
  B(3,2,469,6); B(3,3,475,5); B(3,4,480,1); B(3,5,481,1);
  B(3,6,482,2); B(3,7,484,2); B(3,8,486,0); B(3,9,486,3);
  B(3,10,489,4); B(3,11,493,1); B(3,12,494,3); B(3,13,497,5);
  B(3,14,502,6); B(3,15,508,2); B(3,16,510,0); B(3,17,510,3);
  B(3,18,513,4); B(3,19,517,1); B(3,20,518,3); B(3,21,521,5);
  B(3,22,526,6); B(3,23,532,2); B(3,24,534,0); B(3,25,534,3);
  B(3,26,537,4); B(3,27,541,1); B(3,28,542,3); B(3,29,545,5);
  B(3,30,550,6); B(3,31,556,2); B(3,32,558,0); B(3,33,558,3);
  B(3,34,561,4); B(3,35,565,1); B(3,36,566,3); B(3,37,569,5);
  B(3,38,574,6); B(3,39,580,2); B(3,40,582,0); B(3,41,582,3);
  B(3,42,585,4); B(3,43,589,1); B(3,44,590,3); B(3,45,593,5);
  B(3,46,598,6); B(3,47,604,2); B(3,48,606,0); B(3,49,606,3);
  B(3,50,609,4); B(3,51,613,1); B(3,52,614,3); B(3,53,617,5);
  B(3,54,622,6); B(3,55,628,2); B(3,56,630,3); B(3,57,633,0);
  E(0,4,0,0); E(0,1,0,0); E(0,1,0,1); E(0,3,0,0); E(0,3,0,1);
  E(1,1,2,2); E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(0,2,0,1);
  E(1,0,2,2); E(1,1,1,3); E(0,1,0,0); E(0,1,0,1); E(1,0,1,3);
  E(1,1,2,2); E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(1,1,2,2);
  E(0,1,0,0); E(0,1,0,1); E(0,3,0,0); E(1,0,2,2); E(1,1,1,3);
  E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(0,2,0,1); E(1,1,1,3);
  E(1,2,2,2); E(0,1,0,1); E(1,0,0,0); E(0,0,0,0); E(0,0,0,1);
  E(0,2,0,0); E(0,1,0,0); E(0,1,0,1); E(1,0,2,2); E(1,1,2,2);
  E(0,0,0,0); E(0,0,0,1); E(0,1,0,0); E(1,0,0,0); E(0,0,0,0);
  E(0,0,0,1); E(0,2,0,0); E(1,1,2,2); E(0,1,0,0); E(0,1,0,1);
  E(0,3,0,0); E(1,0,2,2); E(1,1,1,3); E(0,0,0,0); E(0,0,0,1);
  E(0,2,0,0); E(0,2,0,1); E(1,1,1,3); E(1,2,2,2); E(0,1,0,1);
  E(1,0,0,0); E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(0,1,0,0);
  E(0,1,0,1); E(1,0,2,2); E(1,1,2,2); E(0,0,0,0); E(0,0,0,1);
  E(0,1,0,0); E(1,0,0,0); E(0,0,0,0); E(0,0,0,1); E(0,2,0,0);
  E(1,1,2,2); E(0,1,0,0); E(0,1,0,1); E(0,3,0,0); E(1,0,2,2);
  E(1,1,1,3); E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(0,2,0,1);
  E(1,1,1,3); E(1,2,2,2); E(0,1,0,1); E(1,0,0,0); E(0,0,0,0);
  E(0,0,0,1); E(0,2,0,0); E(0,1,0,0); E(0,1,0,1); E(1,0,2,2);
  E(1,1,2,2); E(0,0,0,0); E(0,0,0,1); E(0,1,0,0); E(1,0,0,0);
  E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(1,1,2,2); E(0,1,0,0);
  E(0,1,0,1); E(0,3,0,0); E(1,0,2,2); E(1,1,1,3); E(0,0,0,0);
  E(0,0,0,1); E(0,2,0,0); E(0,2,0,1); E(1,1,1,3); E(1,2,2,2);
  E(0,1,0,1); E(1,0,0,0); E(0,0,0,0); E(0,0,0,1); E(0,2,0,0);
  E(0,1,0,0); E(0,1,0,1); E(1,0,2,2); E(1,1,2,2); E(0,0,0,0);
  E(0,0,0,1); E(0,1,0,0); E(1,0,0,0); E(0,0,0,0); E(0,0,0,1);
  E(0,2,0,0); E(1,1,2,2); E(0,1,0,0); E(0,1,0,1); E(0,3,0,0);
  E(1,0,2,2); E(1,1,1,3); E(0,0,0,0); E(0,0,0,1); E(0,2,0,0);
  E(0,2,0,1); E(1,1,1,3); E(1,2,2,2); E(0,1,0,1); E(1,0,0,0);
  E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(0,1,0,0); E(0,1,0,1);
  E(1,0,2,2); E(1,1,2,2); E(0,0,0,0); E(0,0,0,1); E(0,1,0,0);
  E(1,0,0,0); E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(1,1,2,2);
  E(0,1,0,0); E(0,1,0,1); E(0,3,0,0); E(1,0,2,2); E(1,1,1,3);
  E(0,0,0,0); E(0,0,0,1); E(0,2,0,0); E(0,2,0,1); E(1,1,1,3);
  E(1,2,2,2); E(0,1,0,1); E(1,0,0,0); E(0,0,0,0); E(0,0,0,1);
  E(0,2,0,0); E(0,1,0,0); E(0,1,0,1); E(1,0,2,2); E(1,1,2,2);
  E(0,0,0,0); E(0,0,0,1); E(0,1,0,0); E(1,0,0,0); E(0,0,0,0);
  E(0,0,0,1); E(0,2,0,0); E(1,1,2,2); E(0,1,0,0); E(0,1,0,1);
  E(0,3,0,0); E(1,0,2,2); E(1,1,1,3); E(0,0,0,0); E(0,0,0,1);
  E(0,2,0,0); E(0,2,0,1); E(0,4,0,0); E(1,0,1,3); E(1,1,2,2);
  E(1,3,2,2); E(0,1,0,0); E(0,1,0,1); E(0,3,0,0); E(0,3,0,1);
  E(1,1,1,3); E(1,2,2,2); E(1,3,1,3); E(0,0,0,1); E(0,2,0,1);
  E(1,2,1,3); E(0,-5,0,0); E(0,-5,0,1); E(0,-3,0,1); E(0,-1,0,0);
  E(1,-5,1,3); E(1,-2,1,3); E(1,-1,2,2); E(0,-2,0,1); E(0,-1,0,0);
  E(0,-1,0,0); E(1,-1,2,2); E(0,-2,0,0); E(0,-2,0,1); E(0,-2,0,0);
  E(0,-2,0,1); E(1,-2,2,2); E(0,-3,0,0); E(0,-3,0,1); E(0,-1,0,0);
  E(1,-2,1,3); E(0,-2,0,0); E(0,-2,0,1); E(1,-2,1,3); E(1,-1,2,2);
  E(0,-1,0,0); E(0,-1,0,0); E(1,-1,2,2); E(0,-2,0,0); E(0,-2,0,1);
  E(0,-2,0,0); E(0,-2,0,1); E(1,-2,2,2); E(0,-3,0,0); E(0,-3,0,1);
  E(0,-1,0,0); E(1,-2,1,3); E(0,-2,0,0); E(0,-2,0,1); E(1,-2,1,3);
  E(1,-1,2,2); E(0,-1,0,0); E(0,-1,0,0); E(1,-1,2,2); E(0,-2,0,0);
  E(0,-2,0,1); E(0,-2,0,0); E(0,-2,0,1); E(1,-2,2,2); E(0,-3,0,0);
  E(0,-3,0,1); E(0,-1,0,0); E(1,-2,1,3); E(0,-2,0,0); E(0,-2,0,1);
  E(1,-2,1,3); E(1,-1,2,2); E(0,-1,0,0); E(0,-1,0,0); E(1,-1,2,2);
  E(0,-2,0,0); E(0,-2,0,1); E(0,-2,0,0); E(0,-2,0,1); E(1,-2,2,2);
  E(0,-3,0,0); E(0,-3,0,1); E(0,-1,0,0); E(1,-2,1,3); E(0,-2,0,0);
  E(0,-2,0,1); E(1,-2,1,3); E(1,-1,2,2); E(0,-1,0,0); E(0,-1,0,0);
  E(1,-1,2,2); E(0,-2,0,0); E(0,-2,0,1); E(0,-2,0,0); E(0,-2,0,1);
  E(1,-2,2,2); E(0,-3,0,0); E(0,-3,0,1); E(0,-1,0,0); E(1,-2,1,3);
  E(0,-2,0,0); E(0,-2,0,1); E(1,-2,1,3); E(1,-1,2,2); E(0,-1,0,0);
  E(0,-1,0,0); E(1,-1,2,2); E(0,-2,0,0); E(0,-2,0,1); E(0,-2,0,0);
  E(0,-2,0,1); E(1,-2,2,2); E(0,-3,0,0); E(0,-3,0,1); E(0,-1,0,0);
  E(1,-2,1,3); E(0,-2,0,0); E(0,-2,0,1); E(1,-2,1,3); E(1,-1,2,2);
  E(0,-1,0,0); E(0,-4,0,0); E(0,-4,0,1); E(0,-5,0,0); E(0,-5,0,1);
  E(0,-3,0,0); E(0,-3,0,1); E(0,-1,0,0); E(1,-5,1,3); E(1,-4,2,2);
  E(1,-3,2,2); E(1,-1,2,2); E(0,-4,0,0); E(0,-4,0,1); E(0,-2,0,0);
  E(0,-2,0,1); E(1,-3,1,3); E(0,-3,0,1); E(1,-3,1,3); E(0,0,2,0);
  E(0,0,2,1); E(0,0,4,1); E(1,0,4,2); E(1,0,4,3); E(0,0,1,0);
  E(0,0,1,1); E(0,0,3,0); E(0,0,3,1); E(1,0,3,2); E(1,0,3,3);
  E(1,0,5,2); E(0,0,2,0); E(0,0,2,1); E(0,0,1,0); E(0,0,1,1);
  E(0,0,0,0); E(0,0,0,1); E(1,0,1,3); E(0,0,0,1); E(0,0,1,1);
  E(1,0,1,3); E(0,0,0,0); E(0,0,0,1); E(0,0,2,1); E(1,0,2,2);
  E(0,0,1,0); E(0,0,1,1); E(1,0,2,2); E(1,0,2,3); E(0,0,0,0);
  E(0,0,1,1); E(0,0,0,0); E(0,0,0,1); E(1,0,1,3); E(0,0,0,1);
  E(0,0,1,1); E(1,0,1,3); E(0,0,0,0); E(0,0,0,1); E(0,0,2,1);
  E(1,0,2,2); E(0,0,1,0); E(0,0,1,1); E(1,0,2,2); E(1,0,2,3);
  E(0,0,0,0); E(0,0,1,1); E(0,0,0,0); E(0,0,0,1); E(1,0,1,3);
  E(0,0,0,1); E(0,0,1,1); E(1,0,1,3); E(0,0,0,0); E(0,0,0,1);
  E(0,0,2,1); E(1,0,2,2); E(0,0,1,0); E(0,0,1,1); E(1,0,2,2);
  E(1,0,2,3); E(0,0,0,0); E(0,0,1,1); E(0,0,0,0); E(0,0,0,1);
  E(1,0,1,3); E(0,0,0,1); E(0,0,1,1); E(1,0,1,3); E(0,0,0,0);
  E(0,0,0,1); E(0,0,2,1); E(1,0,2,2); E(0,0,1,0); E(0,0,1,1);
  E(1,0,2,2); E(1,0,2,3); E(0,0,0,0); E(0,0,1,1); E(0,0,0,0);
  E(0,0,0,1); E(1,0,1,3); E(0,0,0,1); E(0,0,1,1); E(1,0,1,3);
  E(0,0,0,0); E(0,0,0,1); E(0,0,2,1); E(1,0,2,2); E(0,0,1,0);
  E(0,0,1,1); E(1,0,2,2); E(1,0,2,3); E(0,0,0,0); E(0,0,1,1);
  E(0,0,0,0); E(0,0,0,1); E(1,0,1,3); E(0,0,0,1); E(0,0,1,1);
  E(1,0,1,3); E(0,0,0,0); E(0,0,0,1); E(0,0,2,1); E(1,0,2,2);
  E(0,0,1,0); E(0,0,1,1); E(1,0,2,2); E(1,0,2,3); E(0,0,0,0);
  E(0,0,1,1); E(0,0,0,0); E(0,0,0,1); E(1,0,1,3); E(0,0,0,1);
  E(0,0,1,1); E(1,0,1,3); E(0,0,0,0); E(1,0,2,2); E(0,0,-5,0);
  E(0,0,-5,1); E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1); E(1,0,-2,2);
  E(1,0,-2,3); E(0,0,-4,0); E(0,0,-4,1); E(0,0,-2,0); E(0,0,-2,1);
  E(1,0,-3,2); E(1,0,-3,3); E(1,0,-1,2); E(1,0,-1,3); E(0,0,-5,0);
  E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1); E(1,0,0,2); E(1,0,0,3);
  E(0,0,-4,0); E(0,0,-2,0); E(0,0,-2,1); E(1,0,-1,2); E(1,0,-1,3);
  E(0,0,-3,0); E(0,0,-2,0); E(0,0,-1,1); E(1,0,0,3); E(0,0,-2,0);
  E(0,0,-2,1); E(0,0,-2,0); E(0,0,-2,1); E(1,0,-1,3); E(0,0,-3,0);
  E(0,0,-3,1); E(0,0,-1,1); E(1,0,0,3); E(0,0,-2,0); E(0,0,-3,0);
  E(0,0,-3,1); E(1,0,-2,3); E(0,0,-4,0); E(0,0,-4,1); E(0,0,-2,0);
  E(0,0,-2,1); E(1,0,-1,2); E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1);
  E(1,0,-1,2); E(1,0,-1,3); E(1,0,0,3); E(0,0,-2,0); E(0,0,-2,1);
  E(0,0,-2,0); E(0,0,-2,1); E(1,0,-1,3); E(0,0,-3,0); E(0,0,-3,1);
  E(0,0,-1,1); E(1,0,0,3); E(0,0,-2,0); E(0,0,-3,0); E(0,0,-3,1);
  E(1,0,-2,3); E(0,0,-4,0); E(0,0,-4,1); E(0,0,-2,0); E(0,0,-2,1);
  E(1,0,-1,2); E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1); E(1,0,-1,2);
  E(1,0,-1,3); E(1,0,0,3); E(0,0,-2,0); E(0,0,-2,1); E(0,0,-2,0);
  E(0,0,-2,1); E(1,0,-1,3); E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1);
  E(1,0,0,3); E(0,0,-2,0); E(0,0,-3,0); E(0,0,-3,1); E(1,0,-2,3);
  E(0,0,-4,0); E(0,0,-4,1); E(0,0,-2,0); E(0,0,-2,1); E(1,0,-1,2);
  E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1); E(1,0,-1,2); E(1,0,-1,3);
  E(1,0,0,3); E(0,0,-2,0); E(0,0,-2,1); E(0,0,-2,0); E(0,0,-2,1);
  E(1,0,-1,3); E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1); E(1,0,0,3);
  E(0,0,-2,0); E(0,0,-3,0); E(0,0,-3,1); E(1,0,-2,3); E(0,0,-4,0);
  E(0,0,-4,1); E(0,0,-2,0); E(0,0,-2,1); E(1,0,-1,2); E(0,0,-3,0);
  E(0,0,-3,1); E(0,0,-1,1); E(1,0,-1,2); E(1,0,-1,3); E(1,0,0,3);
  E(0,0,-2,0); E(0,0,-2,1); E(0,0,-2,0); E(0,0,-2,1); E(1,0,-1,3);
  E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1); E(1,0,0,3); E(0,0,-2,0);
  E(0,0,-3,0); E(0,0,-3,1); E(1,0,-2,3); E(0,0,-4,0); E(0,0,-4,1);
  E(0,0,-2,0); E(0,0,-2,1); E(1,0,-1,2); E(0,0,-3,0); E(0,0,-3,1);
  E(0,0,-1,1); E(1,0,-1,2); E(1,0,-1,3); E(1,0,0,3); E(0,0,-2,0);
  E(0,0,-2,1); E(0,0,-2,0); E(0,0,-2,1); E(1,0,-1,3); E(0,0,-3,0);
  E(0,0,-3,1); E(0,0,-1,1); E(1,0,0,3); E(0,0,-2,0); E(0,0,-3,0);
  E(0,0,-3,1); E(1,0,-2,3); E(0,0,-4,0); E(0,0,-4,1); E(0,0,-2,0);
  E(0,0,-2,1); E(1,0,-1,2); E(0,0,-3,0); E(0,0,-3,1); E(0,0,-1,1);
  E(1,0,-1,2); E(1,0,-1,3); E(1,0,0,3); E(0,0,-2,0); E(0,0,-2,1);
  E(0,0,-5,0); E(0,0,-3,0); E(1,0,-1,2);

% The lengths of the front and back caps on each side, found by measuring the
% stretch where the period holds.
numeric capa[], capb[];
  capa[0] := 4; capb[0] := 4;
  capa[1] := 4; capb[1] := 5;
  capa[2] := 4; capb[2] := 2;
  capa[3] := 7; capb[3] := 2;

% Which pattern to use at position p for size n. Up to the halfway point, count
% from the front end; after that, from the back end. Outside the caps, fold by
% the period of eight cells. The tables were taken from size 58, so the back end
% is counted from 57.
vardef srcpos(expr s, p) =
  if p < floor(nn/2):
    if p < capa[s]: p else: capa[s] + md(p - capa[s], 8) fi
  else:
    begingroup save j; numeric j; j := nn - 1 - p;
      if j < capb[s]: 57 - j else: (57 - capb[s]) - md(j - capb[s], 8) fi
    endgroup
  fi
enddef;

def laydev =
  begingroup save s, p, i, q, rr, cc; numeric s, p, i, q, rr, cc;
    for s = 0 upto 3: for p = 0 upto nn-1:
      q := srcpos(s, p);
      for i = bst[s][q] upto bst[s][q] + bcn[s][q] - 1:
        if s = 0: rr := edr[i];        cc := p + edc[i];
        elseif s = 1: rr := nn-1 + edr[i]; cc := p + edc[i];
        elseif s = 2: rr := p + edr[i];    cc := edc[i];
        else: rr := p + edr[i];            cc := nn-1 + edc[i]; fi
        setedge(rr, cc, edk[i], ekd[i] = 1);
      endfor
    endfor endfor
  endgroup
enddef;

def drawcycle =
  begingroup save r, c, k; numeric r, c, k;
    for r = 0 upto nn-1: for c = 0 upto nn-1: for k = 0 upto 3:
      if known on[r][c][k]: if on[r][c][k]:
        draw (c*uu, -r*uu) -- ((c + dkc[k])*uu, -(r + dkr[k])*uu);
      fi fi
    endfor endfor endfor
  endgroup
enddef;

% Place one cycle. n must leave remainder 2 mod 8 and be at least 18.
%   grid  if true, lay the tile grid underneath.
def showcycle(expr n, grid) =
  begingroup
    boolean on[][][];        % clear what was drawn before
    nn := n;
    drawoptions();
    setboard(nn, nn);
    backdrop(brim);
    if grid: gridboard; fi
    layrule; laydev;
    drawoptions(withpen pencircle scaled hairw withcolor hair);
    drawcycle;
    drawoptions();
  endgroup
enddef;

% ============================================================================
% The one hanging beside it --- the repeating pattern of KTe.jpg
% ============================================================================
% The same 4th floor has another tall hanging
% (https://cs.stanford.edu/~knuth/KTe.jpg). Unlike Merson's, it is not one big
% cycle. Look closely and you see thirty-three small cycles of fourteen on a
% 61x14 board, all thirty-three translates of the same pattern, placed on a
% lattice with spacing five cells down and four across.
%
% Each pattern is a closed knight's cycle through fourteen cells that doesn't
% cross itself. It is six cells wide but spans eleven cells vertically, far more
% than the vertical spacing of five. So neighboring patterns interlock deeply.
% Yet no two edges cross, and that is the trick of this pattern---the knight
% roams outside its own box without touching the next one. Knuth described this
% as laying a module repeatedly.
% All 462 cells have degree 2, and no pair of edges crosses.

numeric mr, mc;   % upper-left cell of the pattern being placed

def me(expr ra, ca, rb, cb) =
  draw ((mc + ca)*uu, -(mr + ra)*uu) -- ((mc + cb)*uu, -(mr + rb)*uu);
enddef;

% One copy of the pattern. Fourteen edges are fourteen cells---a closed cycle
% has two edges at each cell.
def modknot =
  me(0,0, 2,-1);  me(0,0, 2,1);   me(2,-1, 3,1);
  me(2,1, 4,2);   me(3,1, 5,2);   me(4,0, 5,2);
  me(4,0, 6,1);   me(4,2, 6,3);   me(5,1, 6,3);
  me(5,1, 7,2);   me(6,1, 8,2);   me(7,2, 8,4);
  me(8,2, 10,3);  me(8,4, 10,3);
enddef;

% Lay the pattern m times down and k times across. The board becomes
% (5m+6)x(4k+2)---the pattern spans eleven cells down and six across, with
% spacings of five and four. The hanging in the photo has m=11, k=3.
def showmodules(expr m, k, grid) =
  begingroup save i, j; numeric i, j;
    drawoptions();
    setboard(4k + 2, 5m + 6);
    backdrop(brim);
    if grid: gridboard; fi
    drawoptions(withpen pencircle scaled hairw withcolor hair);
    for i = 0 upto m-1: for j = 0 upto k-1:
      mr := 5i; mc := 4j + 1; modknot;
    endfor endfor
    drawoptions();
  endgroup
enddef;

% ============================================================================
% Beside the elevator --- the eight hangings of KTd.jpg
% ============================================================================
% On the same 4th floor, eight small hangings hang one above another
% (https://cs.stanford.edu/~knuth/KTd.jpg). From the top they are 3x10, 4x10,
% ..., 10x10, each the longest noncrossing cycle on its board. Knuth notes that
% Thomas Rayner Dawson and Wolfgang Pauly found the optimum for 8x8 in 1931, and
% that its optimality was confirmed by machine only in 1968.
%
% In all eight every degree is 2, each runs as a single tour, and no pair of
% edges crosses. They have 10, 16, 22, 28, 36, 42, 50 and 54 edges. A closed
% knight's cycle changes cell color at every edge, so its length is always even.

def smalla =   % 3x10, 10 edges
  me(0,1, 1,3); me(0,1, 2,0); me(0,5, 1,3); me(0,5, 1,7);
  me(0,9, 1,7); me(0,9, 2,8); me(1,2, 2,0); me(1,2, 2,4);
  me(1,6, 2,4); me(1,6, 2,8);
enddef;

def smallb =   % 4x10, 16 edges
  me(0,0, 1,2); me(0,0, 2,1); me(0,4, 1,2); me(0,4, 2,3);
  me(0,7, 1,5); me(0,7, 2,6); me(1,3, 2,1); me(1,3, 3,2);
  me(1,5, 2,3); me(1,6, 2,4); me(1,6, 3,5); me(1,8, 2,6);
  me(1,8, 3,9); me(2,4, 3,2); me(2,7, 3,5); me(2,7, 3,9);
enddef;

def smallc =   % 5x10, 22 edges
  me(0,0, 1,2); me(0,0, 2,1); me(0,3, 1,5); me(0,3, 2,4);
  me(0,7, 1,5); me(0,7, 2,6); me(0,9, 1,7); me(0,9, 2,8);
  me(1,1, 2,3); me(1,1, 3,2); me(1,2, 2,4); me(1,7, 3,8);
  me(2,1, 4,0); me(2,3, 4,2); me(2,5, 3,7); me(2,5, 4,6);
  me(2,6, 3,8); me(2,8, 4,9); me(3,2, 4,0); me(3,4, 4,2);
  me(3,4, 4,6); me(3,7, 4,9);
enddef;

def smalld =   % 6x10, 28 edges
  me(0,1, 1,3); me(0,1, 2,2); me(0,5, 1,3); me(0,5, 2,4);
  me(0,7, 1,5); me(0,7, 2,8); me(1,0, 2,2); me(1,0, 3,1);
  me(1,2, 2,4); me(1,2, 3,3); me(1,5, 3,4); me(1,7, 2,5);
  me(1,7, 3,8); me(2,1, 3,3); me(2,1, 4,2); me(2,5, 4,4);
  me(2,6, 3,8); me(2,6, 4,7); me(2,8, 4,9); me(3,1, 5,2);
  me(3,4, 4,2); me(3,5, 4,7); me(3,5, 5,4); me(3,7, 4,9);
  me(3,7, 5,8); me(4,4, 5,2); me(4,6, 5,4); me(4,6, 5,8);
enddef;

def smalle =   % 7x10, 36 edges
  me(0,0, 1,2); me(0,0, 2,1); me(0,4, 1,2); me(0,4, 2,3);
  me(0,5, 1,7); me(0,5, 2,6); me(0,9, 1,7); me(0,9, 2,8);
  me(1,3, 2,1); me(1,3, 3,2); me(1,5, 2,3); me(1,5, 3,4);
  me(1,6, 2,8); me(1,6, 3,7); me(2,2, 3,0); me(2,2, 4,1);
  me(2,4, 3,2); me(2,4, 4,3); me(2,6, 3,4); me(2,9, 3,7);
  me(2,9, 4,8); me(3,0, 5,1); me(3,3, 4,1); me(3,3, 5,2);
  me(3,5, 4,3); me(3,5, 5,6); me(3,8, 4,6); me(3,8, 5,7);
  me(4,4, 5,2); me(4,4, 5,6); me(4,6, 6,7); me(4,8, 6,9);
  me(5,1, 6,3); me(5,5, 6,3); me(5,5, 6,7); me(5,7, 6,9);
enddef;

def smallf =   % 8x10, 42 edges
  me(0,0, 1,2); me(0,0, 2,1); me(0,4, 1,2); me(0,4, 2,3);
  me(0,6, 1,4); me(0,6, 2,7); me(0,9, 1,7); me(0,9, 2,8);
  me(1,3, 2,1); me(1,3, 3,2); me(1,4, 3,3); me(1,5, 2,7);
  me(1,5, 3,6); me(1,7, 3,8); me(2,0, 3,2); me(2,0, 4,1);
  me(2,3, 4,2); me(2,4, 3,6); me(2,4, 4,3); me(2,6, 3,8);
  me(2,6, 4,7); me(2,8, 4,9); me(3,3, 5,2); me(3,5, 4,3);
  me(3,5, 5,6); me(3,7, 4,9); me(3,7, 5,8); me(4,1, 6,0);
  me(4,2, 6,1); me(4,4, 5,2); me(4,4, 6,5); me(4,7, 6,8);
  me(5,3, 6,1); me(5,3, 6,5); me(5,5, 6,7); me(5,5, 7,6);
  me(5,6, 6,8); me(5,8, 7,9); me(6,0, 7,2); me(6,4, 7,2);
  me(6,4, 7,6); me(6,7, 7,9);
enddef;

def smallg =   % 9x10, 50 edges
  me(0,0, 1,2); me(0,0, 2,1); me(0,4, 1,2); me(0,4, 2,3);
  me(0,5, 1,7); me(0,5, 2,6); me(0,9, 1,7); me(0,9, 2,8);
  me(1,3, 2,1); me(1,3, 3,2); me(1,5, 2,3); me(1,5, 3,4);
  me(1,6, 2,8); me(1,6, 3,7); me(2,2, 3,0); me(2,2, 4,1);
  me(2,4, 3,2); me(2,4, 4,3); me(2,6, 3,4); me(2,7, 3,9);
  me(2,7, 4,8); me(3,0, 5,1); me(3,3, 4,1); me(3,3, 5,2);
  me(3,5, 4,3); me(3,5, 5,4); me(3,7, 5,6); me(3,9, 5,8);
  me(4,4, 5,2); me(4,4, 6,3); me(4,6, 5,4); me(4,6, 6,5);
  me(4,8, 5,6); me(5,1, 7,0); me(5,3, 6,1); me(5,3, 7,2);
  me(5,5, 6,3); me(5,5, 7,4); me(5,7, 6,5); me(5,7, 7,8);
  me(5,8, 7,9); me(6,1, 8,2); me(6,4, 7,2); me(6,4, 8,3);
  me(6,6, 7,4); me(6,6, 7,8); me(7,0, 8,2); me(7,5, 8,3);
  me(7,5, 8,7); me(7,9, 8,7);
enddef;

def smallh =   % 10x10, 54 edges
  me(0,1, 1,3); me(0,1, 2,2); me(0,5, 1,3); me(0,5, 2,6);
  me(0,8, 1,6); me(0,8, 2,9); me(1,0, 2,2); me(1,0, 3,1);
  me(1,2, 2,4); me(1,2, 3,3); me(1,5, 3,4); me(1,5, 3,6);
  me(1,6, 2,8); me(2,1, 3,3); me(2,1, 4,2); me(2,4, 4,3);
  me(2,5, 4,4); me(2,5, 4,6); me(2,6, 4,7); me(2,8, 4,7);
  me(2,9, 4,8); me(3,1, 5,0); me(3,4, 5,3); me(3,6, 5,7);
  me(4,2, 5,0); me(4,3, 5,1); me(4,4, 6,3); me(4,6, 6,5);
  me(4,8, 6,9); me(5,1, 7,0); me(5,3, 7,2); me(5,5, 6,3);
  me(5,5, 7,4); me(5,7, 6,5); me(5,8, 6,6); me(5,8, 7,7);
  me(6,2, 7,0); me(6,2, 8,1); me(6,4, 7,2); me(6,4, 8,3);
  me(6,6, 7,4); me(6,7, 7,5); me(6,7, 8,6); me(6,9, 7,7);
  me(7,3, 8,1); me(7,3, 9,2); me(7,5, 8,3); me(7,6, 8,4);
  me(7,6, 9,5); me(7,8, 8,6); me(7,8, 9,9); me(8,4, 9,2);
  me(8,7, 9,5); me(8,7, 9,9);
enddef;

% Draw hanging k (k=1..8, board (k+2)x10) at position mr, mc.
% Names must not end in digits---MetaPost reads them as array subscripts. Hence
% a..h.
def smallcycle(expr k) =
  if k = 1: smalla elseif k = 2: smallb elseif k = 3: smallc
  elseif k = 4: smalld elseif k = 5: smalle elseif k = 6: smallf
  elseif k = 7: smallg else: smallh fi
enddef;

% Just one hanging.
def showsmall(expr k, grid) =
  begingroup
    drawoptions();
    setboard(10, k + 2);
    backdrop(brim);
    if grid: gridboard; fi
    drawoptions(withpen pencircle scaled hairw withcolor hair);
    mr := 0; mc := 0; smallcycle(k);
    drawoptions();
  endgroup
enddef;

% Lay the eight out one above another, as in the photo. The gap between boards
% is one cell. The total height is 3+4+...+10 plus seven gaps, fifty-nine cells.
% The background is laid whole first, then each hanging's tiles and cord go on
% top.
def showallsmall(expr grid) =
  begingroup save k, yy; numeric k, yy;
    drawoptions();
    setboard(10, 59);
    backdrop(brim);
    yy := 0;
    for k = 1 upto 8:
      mr := yy; mc := 0;
      if grid:
        setboard(10, k + 2);
        draw image(gridboard) shifted (0, -yy*uu);
      fi
      drawoptions(withpen pencircle scaled hairw withcolor hair);
      smallcycle(k);
      drawoptions();
      yy := yy + k + 3;
    endfor
  endgroup
enddef;

% Just like the hanging in the photo: white cord on dark tiles.
beginfig(1); walllook; uu := 9; hairw := .8pt; showcycle(58, true); endfig;

% As it would appear in a book: thin black lines on white paper.
beginfig(2); paperlook; uu := 6; hairw := .3pt; showcycle(58, false); endfig;

% Other sizes built by the same construction. In 26 the four caps nearly touch,
% which shows the pattern well; 90 shows how far the inner zigzag reaches.
beginfig(3); paperlook; uu := 12; hairw := .4pt; showcycle(26, true);  endfig;
beginfig(4); paperlook; uu := 16; hairw := .5pt; showcycle(18, true);  endfig;
beginfig(5); paperlook; uu := 4;  hairw := .25pt; showcycle(90, false); endfig;

% The repeating pattern of KTe.jpg. Figure 6 is the hanging in the photo, and
% figure 7 shows a single copy of the pattern, enlarged. Figure 8 lays it out
% wide to show how the patterns interlock.
beginfig(6); walllook;  uu := 9;  hairw := .8pt; showmodules(11, 3, true); endfig;
beginfig(7); paperlook; uu := 20; hairw := .5pt; showmodules(1, 1, true);  endfig;
beginfig(8); paperlook; uu := 9;  hairw := .4pt; showmodules(4, 8, true);  endfig;

% The eight hangings of KTd.jpg. Figure 9 lays them all out as in the photo, and
% figures 10 through 17 are one each, from 3x10 to 10x10.
beginfig(9); walllook; uu := 9; hairw := .8pt; showallsmall(true); endfig;
for kk = 1 upto 8:
  beginfig(9 + kk); paperlook; uu := 16; hairw := .5pt; showsmall(kk, true); endfig;
endfor

end.
