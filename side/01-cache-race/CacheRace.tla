---- MODULE CacheRace ----
\* Model of ts/race.ts: getUser and updateUser running concurrently.
EXTENDS Integers
CONSTANTS Empty, NumReaders, NumWriters
Readers == 1..NumReaders                            \* processes running getUser
Writers == NumReaders+1 .. NumReaders+NumWriters    \* processes running updateUser

\* Values: the user's row is just a number. The db starts at 0, and each writer
\* writes its own id, so every write is distinguishable in a trace.

(* --algorithm CacheRace
variables db = 0, cache = Empty;

\* TODO (ex 2): a define block with CacheOK.

process reader \in Readers
\* TODO (ex 1): local variables, if any.
begin
  \* TODO (ex 1): getUser, one label per atomic step.
  \*   const cached = await cache.get();
  \*   if (cached) return cached;
  \*   const user = await db.get();
  \*   await cache.set(user);
  Read: skip;
end process;

process writer \in Writers
begin
  \*   await db.set(user);          -- the writer writes the value `self`
  \*   await cache.set(undefined);  -- `undefined` is Empty
  Write: db := self;
  Invalidate: cache := Empty;
end process;
end algorithm *)
\* BEGIN TRANSLATION (chksum(pcal) = "a9b4dca2" /\ chksum(tla) = "77fde0a1")
VARIABLES pc, db, cache

vars == << pc, db, cache >>

ProcSet == (Readers) \cup (Writers)

Init == (* Global variables *)
        /\ db = 0
        /\ cache = Empty
        /\ pc = [self \in ProcSet |-> CASE self \in Readers -> "Read"
                                        [] self \in Writers -> "Write"]

Read(self) == /\ pc[self] = "Read"
              /\ TRUE
              /\ pc' = [pc EXCEPT ![self] = "Done"]
              /\ UNCHANGED << db, cache >>

reader(self) == Read(self)

Write(self) == /\ pc[self] = "Write"
               /\ db' = self
               /\ pc' = [pc EXCEPT ![self] = "Invalidate"]
               /\ cache' = cache

Invalidate(self) == /\ pc[self] = "Invalidate"
                    /\ cache' = Empty
                    /\ pc' = [pc EXCEPT ![self] = "Done"]
                    /\ db' = db

writer(self) == Write(self) \/ Invalidate(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Readers: reader(self))
           \/ (\E self \in Writers: writer(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 
====
