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
variables user = Empty; cached = Empty;
begin
  \*   const cached = await cache.get();
  \*   if (cached) return cached;
  \*   const user = await db.get();
  \*   await cache.set(user);
  Fetch: cached := cache;
  Check: if cached /= Empty then goto "Done" end if;
  Read: user := db;
  Persist: if cache = Empty then cache := user end if;
end process;

process writer \in Writers
begin
  \*   await db.set(user);          -- the writer writes the value `self`
  \*   await cache.set(undefined);  -- `undefined` is Empty
  Write: db := self;
  Invalidate: cache := Empty;
end process;
end algorithm *)
\* BEGIN TRANSLATION (chksum(pcal) = "39af7711" /\ chksum(tla) = "33d59a2d")
VARIABLES pc, db, cache

(* define statement *)
WritersDone == \A w \in Writers : pc[w] = "Done"
ReadersDone == \A r \in Readers : pc[r] = "Done"
AllDone == WritersDone /\ ReadersDone
CacheOK == AllDone => cache = Empty \/ cache = db

VARIABLES user, cached

vars == << pc, db, cache, user, cached >>

ProcSet == (Readers) \cup (Writers)

Init == (* Global variables *)
        /\ db = 0
        /\ cache = Empty
        (* Process reader *)
        /\ user = [self \in Readers |-> Empty]
        /\ cached = [self \in Readers |-> Empty]
        /\ pc = [self \in ProcSet |-> CASE self \in Readers -> "Fetch"
                                        [] self \in Writers -> "Write"]

Fetch(self) == /\ pc[self] = "Fetch"
               /\ cached' = [cached EXCEPT ![self] = cache]
               /\ pc' = [pc EXCEPT ![self] = "Check"]
               /\ UNCHANGED << db, cache, user >>

Check(self) == /\ pc[self] = "Check"
               /\ IF cached[self] /= Empty
                     THEN /\ pc' = [pc EXCEPT ![self] = "Done"]
                     ELSE /\ pc' = [pc EXCEPT ![self] = "Read"]
               /\ UNCHANGED << db, cache, user, cached >>

Read(self) == /\ pc[self] = "Read"
              /\ user' = [user EXCEPT ![self] = db]
              /\ pc' = [pc EXCEPT ![self] = "Persist"]
              /\ UNCHANGED << db, cache, cached >>

Persist(self) == /\ pc[self] = "Persist"
                 /\ IF cache = Empty
                       THEN /\ cache' = user[self]
                       ELSE /\ TRUE
                            /\ cache' = cache
                 /\ pc' = [pc EXCEPT ![self] = "Done"]
                 /\ UNCHANGED << db, user, cached >>

reader(self) == Fetch(self) \/ Check(self) \/ Read(self) \/ Persist(self)

Write(self) == /\ pc[self] = "Write"
               /\ db' = self
               /\ pc' = [pc EXCEPT ![self] = "Invalidate"]
               /\ UNCHANGED << cache, user, cached >>

Invalidate(self) == /\ pc[self] = "Invalidate"
                    /\ cache' = Empty
                    /\ pc' = [pc EXCEPT ![self] = "Done"]
                    /\ UNCHANGED << db, user, cached >>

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
