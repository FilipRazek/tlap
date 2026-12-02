# Side quest 1: a real race in TypeScript

`ts/race.ts` puts a cache in front of a database. `getUser` fills the cache
on a miss, and `updateUser` writes the db and then invalidates the cache.
Each store call waits a random network delay, then takes effect atomically.

`cd ts && npm run repro`: about 1–2% of runs end with the cache holding an
old value **forever**. Goal: find out why with TLC.

You write all the TLA+/PlusCal. I handle the TypeScript, the `.cfg`, and
reruns.

1. **Model it**, one small step at a time. Rule: JS runs uninterrupted
   between two `await`s, so each `await` gets its own label. After each
   step, run TLC and compare the number of distinct states.
   - **1a. The writer.** Replace `Write: skip` with two labeled steps.
     → 6 distinct states.
   - **1b. The reader, without the cache check.** Pretend `getUser` always
     misses: read the db into a local variable, then write it into the
     cache. → 15 distinct states.
   - Question: which bugs would TLC *miss* if all of `getUser` were a
     single label?
2. **What "correct" means.** In a `define` block, write `CacheOK`: once all
   processes are done, the cache is empty or agrees with the db. Then
   uncomment it in the `.cfg` and run.
   - Gotcha: `ProcSet` isn't defined yet inside `define`; use
     `Readers \cup Writers`.
   - Why the "once all done" guard? What harmless state would an unguarded
     version flag?
3. **Read the trace.** Retell it as two HTTP requests: which `await`
   finished when? Why does the repro hit it only ~1–2% of the time, while
   TLC finds it right away?
4. **The cache check.** Add a first step to the reader: if the cache holds
   a value, the reader is finished (jump to the end of the process).
   TLC reports the same trace as before.
   - This is what makes the stale value permanent in the real code: every
     later `getUser` hits the cache and returns the stale value without
     asking the db, until the next `updateUser`.
5. **Predict a tempting fix.** "Invalidate first, then write the db."
   Write down whether it works (and the bad interleaving, if any), then edit
   the writer and check.
6. **Design a real fix.** It must pass with `NumReaders = 2`,
   `NumWriters = 2`. Hint, if needed: the reader needs to know "did an
   invalidation happen since I read the db?", and the cache must check that
   atomically when the reader writes. Then I'll port it to `race.ts` and
   rerun the repro (expect 0/1000).
