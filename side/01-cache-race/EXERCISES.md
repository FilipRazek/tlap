# Side quest 1: a real race in TypeScript

`ts/` is a tiny user service with a cache in front of a database
(*cache-aside*): `getUser` fills the cache on a miss, `updateUser` writes the
database and then invalidates the cache. Each call to `Db`/`Cache` waits a
random network delay, then takes effect atomically.

`cd ts && npm run repro`: about 1–2% of runs end with the cache holding an
old value **forever**. Goal: find out why with TLC, not by staring at code.

The skeleton has all the plumbing (TS code inline, `AllDone`, the `.cfg`).
What's left are the decisions that matter. You decide, I do the busywork
(swapping lines, porting to TS, bumping constants).

1. **Decide the atomic steps.** Replace `Read: skip` / `Write: skip` with
   labeled steps. Rule: JS runs uninterrupted between two `await`s.
   - Why is it fine to put `cached` and its `if` in one label, even though
     they're two lines of TS?
   - What would go wrong (what bugs would TLC *miss*) if you put all of
     `getUser` under a single label?
2. **Decide what "correct" means.** Fill in `CacheOK`. Note it must hold in
   *every* state, so think about why it's guarded by `AllDone`: what
   harmless state would an unguarded version flag?
3. **Read the trace.** Retell TLC's trace as two HTTP requests: which
   `await` finished when? Why is the staleness permanent? Why does the repro
   hit it only ~1–2% of the time, while TLC finds it in seconds?
4. **Predict a tempting fix.** "Invalidate first, then write the db." Will it
   work? Write down your answer (and the bad interleaving, if any) *before*
   I swap the lines and run TLC.
5. **Design a real fix.** Describe or write a fix; it must pass with
   `NumReaders = 2`, `NumWriters = 2`. Hint, if needed: the reader needs a
   way to know "did an invalidation happen since I read the db?", and the
   cache must check that atomically when the reader writes.
   Then I'll port it to the TypeScript and rerun the repro (expect 0/1000).
