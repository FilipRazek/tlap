# Side quest 1: a real race in TypeScript

`ts/` is a tiny user service with a cache in front of a database
(*cache-aside*): `getUser` fills the cache on a miss, `updateUser` writes the
database and then invalidates the cache. Each call to `Db`/`Cache` waits a
random network delay, then takes effect atomically.

Run it:
```
cd ts && npm run repro
```
About 1–2% of runs end with the cache holding an old value **forever**: every
later `getUser` returns stale data. The goal: find out why with TLC instead of
by staring at the code.

1. **Model it.** Read `ts/src/userService.ts` and fill in the two processes in
   `CacheRace.tla`. The key modeling question: what are the atomic steps? In
   JavaScript, code between two `await`s runs without interruption. Each label
   should correspond to one `Db`/`Cache` call.
   - `return cached` early exit: `goto Done`.
   - The `if (user)` check can be dropped: the user always exists here.
2. **The property.** "After everyone has finished, the cache is either empty
   or agrees with the db." Write it as an invariant (lesson 5: `pc`), add it to
   the `.cfg`, and run TLC.
3. **Read the trace.** Retell TLC's trace as a story about two HTTP requests:
   which `await` finished when? Why is the resulting staleness permanent, not
   just a brief glitch? Why does the repro hit it only ~1–2% of the time, while
   TLC finds it right away?
4. **A tempting fix.** Swap the two lines of `updateUser` (invalidate the
   cache first, then write the db). Before running TLC: do you think it works?
   Then check.
5. **A real fix.** Design a fix and prove it with TLC, using
   `NumReaders = 2` and `NumWriters = 2`. Hint, if needed: the reader needs a
   way to know "did an invalidation happen since I read the db?", and the
   cache must be able to check that atomically when the reader writes.
   Optionally, port your fix back to the TypeScript and rerun the repro.
