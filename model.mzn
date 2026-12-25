% Instance: FG-4DF85F9DD5
% Meridian Logistics Night Shift Scheduling Model (Reconciled Sections A-G)

enum Job = { J1, J2, J3, J4, J5, J6, J7, J8, J9, J10, J11, J12, J13, J14, J15, J16, J17, J18 };
enum Line = { M1, M2, M3, M4, M5, M6 };

array[Line] of int: tier = [1, 2, 3, 4, 5, 6];

array[Job, Line] of int: cost = [|
  7, 13, 12,  2,  8, 11 | % J1
  8,  7,  7,  1,  7, 13 | % J2
  8, 13,  9,  9,  3,  9 | % J3
  8,  1,  8,  9,  9,  9 | % J4
  8, 12, 11,  7, 11,  1 | % J5
  8, 11,  9,  9,  9,  1 | % J6
  7,  7,  9,  3,  8, 11 | % J7
  2, 13,  8, 10, 12, 11 | % J8
 11,  7, 12, 10,  2,  1 | % J9
  7,  7,  1,  7, 13, 11 | % J10
 13,  7,  3,  9,  9, 13 | % J11
  9,  7,  3,  7,  8,  9 | % J12
 13, 12, 11, 12, 11,  1 | % J13
  1, 13,  9, 12, 13,  9 | % J14
  9,  3,  9, 11, 12,  7 | % J15
 10,  1, 12, 12, 12,  8 | % J16
  2,  7, 13, 10,  9,  8 | % J17
 13, 10,  8, 10,  9,  1   % J18
|];

% Section B reconciled with Section G (J6 cleared for M2, M3, M5, M6)
array[Job] of set of Line: eligible = [
  {M1, M2, M4, M5},     % J1
  {M2, M4, M5, M6},     % J2
  {M1, M2, M5, M6},     % J3
  {M1, M2, M3, M4},     % J4
  {M2, M4, M5, M6},     % J5
  {M2, M3, M5, M6},     % J6 (Section G waiver overrides Section F)
  {M1, M2, M4, M6},     % J7
  {M1, M6},             % J8
  {M5, M6},             % J9
  {M2, M3, M5},         % J10
  {M2, M3, M4},         % J11
  {M2, M3, M4, M6},     % J12
  {M2, M4, M6},         % J13
  {M1, M2, M3, M5},     % J14
  {M2, M3, M5},         % J15
  {M1, M2},             % J16
  {M1, M3, M5, M6},     % J17
  {M3, M6}              % J18
];

array[Job] of var Line: assign;

% Section B+G eligibility
constraint forall(j in Job)(assign[j] in eligible[j]);

% Section A: line capacity <= 4
constraint forall(m in Line)(count(j in Job)(assign[j] == m) <= 4);

% Section E2: M1 runs exactly 3 jobs
constraint count(j in Job)(assign[j] == M1) == 3;

% Section C: separations
constraint assign[J18] != assign[J9];
constraint assign[J1]  != assign[J14];
constraint assign[J4]  != assign[J6];
constraint assign[J12] != assign[J6];
constraint assign[J1]  != assign[J3];

% Section D: tier precedence (strictly lower tier number)
constraint tier[assign[J12]] < tier[assign[J18]];
constraint tier[assign[J16]] < tier[assign[J13]];
constraint tier[assign[J17]] < tier[assign[J1]];
constraint tier[assign[J4]]  < tier[assign[J10]];

var int: total_cost = sum(j in Job)(cost[j, assign[j]]);
solve minimize total_cost;
