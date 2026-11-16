------------------------------ MODULE TwoPhase ------------------------------
(***************************************************************************)
(* Lesson 7: A distributed protocol, two-phase commit.                     *)
(*                                                                         *)
(* A transaction manager (TM) and resource managers (RMs) must agree:      *)
(* either every RM commits or every RM aborts.                             *)
(*   1. Each RM, while "working", either prepares (sends "Prepared" to the *)
(*      TM) or decides on its own to abort.                                *)
(*   2. Once all RMs are prepared, the TM may commit: it sends "Commit".   *)
(*      While still undecided it may instead abort: it sends "Abort".      *)
(*   3. RMs act on the TM's decision when they receive it.                 *)
(*                                                                         *)
(* The network is the variable `msgs`: the SET of messages sent so far.    *)
(*   send a message m:   msgs' = msgs \cup {m}                             *)
(*   receive m:          a guard  m \in msgs  (nothing is removed)         *)
(***************************************************************************)
CONSTANT RM                      \* the resource managers, e.g. {r1, r2, r3}

VARIABLES rmState,               \* rmState[r]: the state of RM r
          tmState,               \* the TM's state
          tmPrepared,            \* the RMs the TM has heard "Prepared" from
          msgs                   \* every message sent so far
vars == <<rmState, tmState, tmPrepared, msgs>>

Messages == [type : {"Prepared"}, rm : RM] \cup [type : {"Commit", "Abort"}]

TypeOK == /\ rmState \in [RM -> {"working", "prepared", "committed", "aborted"}]
          /\ tmState \in {"init", "committed", "aborted"}
          /\ tmPrepared \subseteq RM
          /\ msgs \subseteq Messages

Init == /\ rmState = [r \in RM |-> "working"]
        /\ tmState = "init"
        /\ tmPrepared = {}
        /\ msgs = {}

(***************************************************************************)
(* The TM's actions                                                        *)
(***************************************************************************)
TMRcvPrepared(r) == /\ tmState = "init"
                    /\ [type |-> "Prepared", rm |-> r] \in msgs
                    /\ tmPrepared' = tmPrepared \cup {r}
                    /\ UNCHANGED <<rmState, tmState, msgs>>

TMCommit == /\ tmState = "init"
            /\ tmPrepared = RM
            /\ tmState' = "committed"
            /\ msgs' = msgs \cup {[type |-> "Commit"]}
            /\ UNCHANGED <<rmState, tmPrepared>>

TMAbort == /\ tmState = "init"
           /\ tmState' = "aborted"
           /\ msgs' = msgs \cup {[type |-> "Abort"]}
           /\ UNCHANGED <<rmState, tmPrepared>>

(***************************************************************************)
(* The RMs' actions                                                        *)
(***************************************************************************)
\* TODO (exercise 1): RMPrepare(r), RMChooseToAbort(r),
\*                    RMRcvCommitMsg(r), RMRcvAbortMsg(r)

Decided == \A r \in RM : rmState[r] \in {"committed", "aborted"}

Terminating == Decided /\ UNCHANGED vars

\* TODO (exercise 1): add the RM actions
Next == \/ TMCommit
        \/ TMAbort
        \/ \E r \in RM : TMRcvPrepared(r)
        \/ Terminating

Spec == Init /\ [][Next]_vars

\* TODO (exercise 2): Consistency
=============================================================================
