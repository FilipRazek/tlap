------------------------------- MODULE Mutex -------------------------------
(***************************************************************************)
(* Lesson 6: Liveness & fairness.                                          *)
(*                                                                         *)
(* Lesson 5's lock, stripped down: no counter, just a one-step critical   *)
(* section CS. So far every property we checked was SAFETY ("nothing bad  *)
(* ever happens", checked state by state). Now: LIVENESS ("something good *)
(* eventually happens"), which is a property of whole behaviors.          *)
(***************************************************************************)
EXTENDS Naturals

CONSTANT N
Procs == 1..N

VARIABLES lock, pc
vars == <<lock, pc>>

AllDone == \A p \in Procs : pc[p] = "Done"

Init == /\ lock = FALSE
        /\ pc = [p \in Procs |-> "Acquire"]

Acquire(self) == /\ pc[self] = "Acquire"
                 /\ lock = FALSE
                 /\ lock' = TRUE
                 /\ pc' = [pc EXCEPT ![self] = "CS"]

CS(self) == /\ pc[self] = "CS"
            /\ pc' = [pc EXCEPT ![self] = "Release"]
            /\ UNCHANGED lock

Release(self) == /\ pc[self] = "Release"
                 /\ lock' = FALSE
                 /\ pc' = [pc EXCEPT ![self] = "Acquire"]

Proc(self) == Acquire(self) \/ CS(self) \/ Release(self)

Terminating == AllDone /\ UNCHANGED vars

Next == \/ \E self \in Procs : Proc(self)
        \/ Terminating

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

MutualExclusion == \A p1, p2 \in Procs : pc[p1] = "CS" /\ pc[p2] = "CS" => p1 = p2
NoStarvation == \A p \in Procs : pc[p] = "Acquire" ~> pc[p] = "CS"

Termination == <>AllDone
=============================================================================
