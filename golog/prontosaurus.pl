:- dynamic controller/1.
:- discontiguous
    fun_fluent/1,
    rel_fluent/1,
    proc/2,
    causes_true/3,
    causes_val/3,
    causes_val/4,
    causes_false/3.

% There is nothing to do caching on (required becase cache/1 is static)
cache(_) :- fail.

width(3).
height(3).

ambulance(a1).

patient(p1).
patient(p2).

hospital(h1).
hospital(h2).
hospital(h3).

fun_fluent(hospitalAtX(H)) :- hospital(H).
fun_fluent(hospitalAtY(H)) :- hospital(H).

% --- FLUENT FUNZIONALI ---

fun_fluent(ambulanceAtX(A)) :- ambulance(A).
causes_val(left(A), ambulanceAtX(A), N, N is ambulanceAtX(A) - 1).
causes_val(right(A), ambulanceAtX(A), N, N is ambulanceAtX(A) + 1).

fun_fluent(ambulanceAtY(A)) :- ambulance(A).
causes_val(up(A), ambulanceAtY(A), N, N is ambulanceAtY(A) - 1).
causes_val(down(A), ambulanceAtY(A), N, N is ambulanceAtY(A) + 1).

fun_fluent(patientAtX(P)) :- patient(P).
fun_fluent(patientAtY(P)) :- patient(P).
causes_val(drop(_, P, H), patientAtX(P), hospitalAtX(H)).
causes_val(drop(_, P, H), patientAtY(P), hospitalAtY(H)).
causes_val(pickUp(_, P), patientAtX(P), nil).
causes_val(pickUp(_, P), patientAtY(P), nil).

% --- FLUENT RELAZIONALI ---

rel_fluent(pickedUp(A, P)) :- ambulance(A), patient(P).
causes_true(pickUp(A, P), pickedUp(A, P), true).
causes_false(drop(A, P, _), pickedUp(A, P), true).


rel_fluent(dropped(P)) :- patient(P).
causes_true(drop(_, P, _), dropped(P), true).
causes_false(evacuate(H), dropped(P), true) :-
    forall(patient(P),
        (hospitalAtX(H) = patientAtX(P),
         hospitalAtY(H) = patientAtY(P) ->
         true ; true)
    ).

rel_fluent(closedDoors(H)) :- hospital(H).
causes_true(close_doors(H), closedDoors(H), true).
causes_false(reopen_doors(H), closedDoors(H), true).
causes_true(evacuate(H), closedDoors(H), true).

rel_fluent(evacuated(H)) :- hospital(H).
causes_true(evacuate(H), evacuated(H), true).

rel_fluent(suitable(H, P)) :- hospital(H), patient(P).
causes_false(evacuate(H), suitable(H, _), true).

rel_fluent(some_changes).
causes_true(close_doors(_), some_changes, true).
causes_true(evacuate(_), some_changes, true).
causes_true(reopen_doors(_), some_changes, true).

/* PRIMITIVE ACTIONS */
prim_action(up(A)) :- ambulance(A).
poss(up(A), (
    ambulanceAtY(A) > 0
)).

prim_action(down(A)) :- ambulance(A).
poss(down(A), (
    ambulanceAtY(A) < H
)) :- height(H).

prim_action(left(A)) :- ambulance(A).
poss(left(A), (
    ambulanceAtX(A) > 0
)).

prim_action(right(A)) :- ambulance(A).
poss(right(A), (
    ambulanceAtX(A) < W
)) :- width(W).

prim_action(pickUp(A, P)) :- ambulance(A), patient(P).
poss(pickUp(A, P), (
    \+ (dropped(P)),
    \+ (pickedUp(A, _)),
    ambulanceAtX(A) = patientAtX(P),
    ambulanceAtY(A) = patientAtY(P)
)).

prim_action(drop(A, P, H)) :- ambulance(A), patient(P), hospital(H).
poss(drop(A, P, H), (
    pickedUp(A, P),
    ambulanceAtX(A) = hospitalAtX(H),
    ambulanceAtY(A) = hospitalAtY(H),
    suitable(H, P),
    \+ (closedDoors(H))
)).

/* EXOGENOUS ACTIONS */

exog_action(close_doors(H)) :- hospital(H).

exog_action(evacuate(H)) :- hospital(H).

exog_action(reopen_doors(H)) :- hospital(H).

prim_action(Act) :- exog_action(Act).

poss(close_doors(H), (
    \+ (closedDoors(H))
)) :- hospital(H).

poss(reopen_doors(H), (
    closedDoors(H),
    \+ (evacuated(H))
)) :- hospital(H).

poss(evacuate(H), (
    \+ (closedDoors(H))
)) :- hospital(H).

/* INITIAL STATE */

initially(hospitalAtX(h1), 2).
initially(hospitalAtY(h1), 0).

initially(hospitalAtX(h2), 0).
initially(hospitalAtY(h2), 2).

initially(hospitalAtX(h3), 3).
initially(hospitalAtY(h3), 3).

initially(ambulanceAtX(a1), 0).
initially(ambulanceAtY(a1), 2).

initially(patientAtX(p1), 0).
initially(patientAtY(p1), 0).

initially(patientAtX(p2), 3).
initially(patientAtY(p2), 1).

initially(suitable(h1, p1), true).
initially(suitable(h2, p1), true).
initially(suitable(h3, p1), false).
initially(suitable(h1, p2), true).
initially(suitable(h2, p2), false).
initially(suitable(h3, p2), true).

initially(dropped(p1), false).
initially(dropped(p2), false).

initially(pickedUp(a1, p1), false).
initially(pickedUp(a1, p2), false).

initially(closedDoors(h1), false).
initially(closedDoors(h2), false).
initially(closedDoors(h3), false).

initially(evacuated(h1), false).
initially(evacuated(h2), false).
initially(evacuated(h3), false).


/* COMPLEX ACTIONS */

proc(drive_to_X(A, X),
  if(ambulanceAtX(A) < X, right(A), left(A))
) :- ambulance(A).

proc(drive_to_Y(A, Y),
  if(ambulanceAtY(A) < Y, down(A), up(A))
) :- ambulance(A).

proc(drive_to(A, X, Y), [
  while(neg(ambulanceAtX(A) = X),
    drive_to_X(A, X)),
  while(neg(ambulanceAtY(A) = Y),
    drive_to_Y(A, Y))
]) :- ambulance(A).

proc(drive_to_patient(A,P),
    drive_to(A, patientAtX(P), patientAtY(P))
) :- ambulance(A).

proc(drive_to_hospital(A, H),
    drive_to(A, hospitalAtX(H), hospitalAtY(H))
) :- ambulance(A).

proc(pickup_and_drop(A, P, H),
  [
    if(pickedUp(A, P), [], [
      drive_to_patient(A, P),
      pickUp(A, P)
    ]),
    drive_to_hospital(A, H),
    drop(A, P, H)
  ]
).

proc(pi_choose_and_drop,
  pi([A, P, H],
    [
      ?(\+ dropped(P)),
      ?(suitable(H, P)),
      ?(neg(closedDoors(H))),
      pickup_and_drop(A, P, H)
    ]
  )
) :- ambulance(A), patient(P), hospital(H).

proc(control(drop_one), [
  pi_choose_and_drop
]).

proc(some_undropped,
    some(p, and(patient(p), \+ dropped(p)))
).

proc(control(full_search), search(full_search)).
proc(full_search, [
  star(pi_choose_and_drop),
  ?(neg(some_undropped))
]).

proc(control(reactive_to_exog), [prioritized_interrupts([
  interrupt(some_undropped, [
    if(some_changes, unset(some_changes), []),
    gexec(neg(some_changes), search(full_search))
  ])
])]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  INFORMATION FOR THE EXECUTOR
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Translations of domain actions to real actions (one-to-one)
actionNum(X, X).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EOF
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%