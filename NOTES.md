# Notes

## Lesson 1: State machines

### Temporal formulas
- `[]` means "always": true at every point of the behavior.
- `[Next]_hr` means either a `Next` step or a stuttering step (`hr` doesn't change).

### Invariants (Ex 2)
- `NotThirteen` is redundant: `hr \in 1..12` implies `hr /= 13`, i.e. `TypeOK => NotThirteen`.
- Corollary: `TypeOK \/ NotThirteen` simplifies to just `NotThirteen`, a much weaker
  invariant (it allows hr = 0, 50, ...).

## Lesson 3: Functions & constants

### Records
- Records are functions whose domain is a set of strings.

## Lesson 6: Liveness & fairness

### Weak fairness
- `WF_vars(Next)` means weak fairness: if a `Next` step that changes `vars` can happen,
  it will eventually happen.
- This isn't the same as `Termination`, which checks that there is no deadlock.
  Not changing is OK for correctness (final state), and OK for liveness only in the
  final state.

## Side quest 1: Cache race

### Reading the trace (Ex 3)
- The bad interleaving: `const user = await db.get();`, then the entire write
  (`db.set` and the invalidation), then the reader persists the old value in the cache.
- Why the repro rarely hits it: TLC is not TS. It checks all code paths; TS only goes
  through one.

### Invalidate first, then write the db (Ex 5)
- Prediction: doesn't fix it. Invalidate; fetch; check (cache is empty, so move to
  read); read; write; persist: the reader writes to the cache a different value from
  the written value. Confirmed by TLC.
