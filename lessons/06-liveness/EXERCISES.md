# Lesson 6 — Exercises

Goal: go from **safety** ("nothing bad ever happens", which an invariant checks
state by state) to **liveness** ("something good eventually happens", which is
a property of a whole, infinite behavior).

New temporal operators:
- `<>P`: "eventually P". P is true at some point of the behavior.
- `P ~> Q`: "P leads to Q". Whenever P is true, Q is true then or later.
  Same as `[](P => <>Q)`.

Liveness properties go in the `.cfg` as `PROPERTY Name`, not `INVARIANT`.

1. **Eventually.** Define `Termination == <>AllDone` and check it.
   Before running: does it hold? TLC's counterexample will end in
   `Stuttering`. Which steps does `[][Next]_vars` allow that make this
   behavior legal?
2. **Weak fairness.** `WF_vars(A)` means: if an `A` step that changes `vars` is
   enabled *continuously*, one eventually happens. Add `WF_vars(Next)` to `Spec`
   (it's just another conjunct) and check that `Termination` holds.
   - Question: once everyone is `"Done"`, `Next` is still enabled (through
     `Terminating`). So why doesn't `WF_vars(Next)` force TLC to keep taking
     steps forever?
3. **Starvation.** Make the processes run forever: `Release` goes back to
   `"Acquire"` instead of `"Done"`. Drop `Termination` from the `.cfg` and check
   `NoStarvation == \A p \in Procs : pc[p] = "Acquire" ~> pc[p] = "CS"`.
   Read TLC's trace (look for `Back to state`): who is starving, and why
   is that consistent with `WF_vars(Next)`?
4. **Fairness per process.** Replace `WF_vars(Next)` with
   `\A p \in Procs : WF_vars(Proc(p))`. Does `NoStarvation` hold now? If not,
   in the trace, is `Acquire` of the starving process *continuously* enabled?
   Then try `SF_vars(Proc(p))` (strong fairness: enabled *infinitely often*
   is enough).
