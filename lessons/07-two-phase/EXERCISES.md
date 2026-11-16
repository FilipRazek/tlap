# Lesson 7 — Exercises

Goal: specify a distributed protocol. There are no shared variables between
the machines here; they only communicate through `msgs`, the set of messages
sent so far.

New in the `.cfg`: `RM = {r1, r2, r3}`. The names `r1`, `r2` and `r3` are
*model values*: distinct, opaque things. TLC can only compare them for equality.

As given, TLC reports a deadlock: the TM can abort, but no RM can ever act.

1. **The RMs.** Write the four RM actions and add them to `Next`:
   - `RMPrepare(r)`: a working RM becomes prepared and tells the TM.
   - `RMChooseToAbort(r)`: a working RM aborts on its own (no message).
   - `RMRcvCommitMsg(r)` and `RMRcvAbortMsg(r)`: an RM obeys the TM's decision.

   You should get **288 distinct states**, and `TypeOK` should hold.
   - Question: nothing is ever removed from `msgs`. Why does that mean the
     spec already allows messages to be *reordered* and *duplicated*,
     without any extra actions?
2. **Consistency.** Define the invariant: no RM has committed while another
   has aborted. Add it to the `.cfg` and check it.
3. **Break it.** Delete `tmState = "init"` from `TMAbort`. Before running:
   what's the shortest story that ends in an inconsistent state? Compare with
   TLC's trace, then restore the line.
4. **Lost messages.** Add `LoseMsg`, which removes any one message from
   `msgs`, to `Next`. TLC reports a deadlock. `Terminating` already covers
   runs that have finished, so this is a real stuck state.
   - Who is stuck, and what are they waiting for? Why can't that RM just
     decide on its own?
   - Losing a message removes a possible step and never adds one. Why does
     that mean it can't break a safety property like `Consistency`?
