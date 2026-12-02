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

define
  WritersDone == \A w \in Writers : pc[w] = "Done"
  ReadersDone == \A r \in Readers : pc[r] = "Done"
  AllDone == WritersDone /\ ReadersDone
  CacheOK == AllDone => cache = Empty \/ cache = db
end define

process reader \in Readers
variables user = Empty;
begin
  \* TODO (ex 1): getUser, one label per atomic step.
  \*   const cached = await cache.get();
  \*   if (cached) return cached;
  \*   const user = await db.get();
  \*   await cache.set(user);
  Read: user := db;
  Persist: cache := user;
end process;

process writer \in Writers
begin
  \*   await db.set(user);          -- the writer writes the value `self`
  \*   await cache.set(undefined);  -- `undefined` is Empty
  Write: db := self;
  Invalidate: cache := Empty;
end process;
end algorithm *)
\* BEGIN TRANSLATION (chksum(pcal) = "9307ab0f" /\ chksum(tla) = "a67ed188")
VARIABLES pc, db, cache

(* define statement *)
WritersDone == \A w \in Writers : pc[w] = "Done"
ReadersDone == \A r \in Readers : pc[r] = "Done"
AllDone == WritersDone /\ ReadersDone
CacheOK == AllDone => cache = Empty \/ cache = db

VARIABLE user

vars == << pc, db, cache, user >>

ProcSet == (Readers) \cup (Writers)

Init == (* Global variables *)
        /\ db = 0
        /\ cache = Empty
        (* Process reader *)
        /\ user = [self \in Readers |-> Empty]
        /\ pc = [self \in ProcSet |-> CASE self \in Readers -> "Read"
                                        [] self \in Writers -> "Write"]

Read(self) == /\ pc[self] = "Read"
              /\ user' = [user EXCEPT ![self] = db]
              /\ pc' = [pc EXCEPT ![self] = "Persist"]
              /\ UNCHANGED << db, cache >>

Persist(self) == /\ pc[self] = "Persist"
                 /\ cache' = user[self]
                 /\ pc' = [pc EXCEPT ![self] = "Done"]
                 /\ UNCHANGED << db, user >>

reader(self) == Read(self) \/ Persist(self)

Write(self) == /\ pc[self] = "Write"
               /\ db' = self
               /\ pc' = [pc EXCEPT ![self] = "Invalidate"]
               /\ UNCHANGED << cache, user >>

Invalidate(self) == /\ pc[self] = "Invalidate"
                    /\ cache' = Empty
                    /\ pc' = [pc EXCEPT ![self] = "Done"]
                    /\ UNCHANGED << db, user >>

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
