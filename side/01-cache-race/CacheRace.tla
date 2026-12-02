---- MODULE CacheRace ----
\* Model of ts/src/userService.ts: getUser and updateUser running concurrently.
EXTENDS Integers
CONSTANTS Empty, NumReaders, NumWriters
Readers == 1..NumReaders                            \* processes running getUser
Writers == NumReaders+1 .. NumReaders+NumWriters    \* processes running updateUser

\* Values: the user's row is just a number. The db starts at 0, and each writer
\* writes its own id, so every write is distinguishable in a trace.

(* --algorithm CacheRace
variables db = 0, cache = Empty;

define
  AllDone == \A p \in Readers \cup Writers : pc[p] = "Done"

  \* DECISION (ex 2): what must be true of `cache` once everyone is done?
  CacheOK == AllDone => TRUE
end define;

\* DECISION (ex 1): split each method into labeled atomic steps. A label is a
\* point where another process may run in between. Syntax reminders:
\*   Label: cache := Empty;            \* assignment
\*   Label: if cache /= Empty then goto Done; end if;
\* The `if (user)` check can be dropped: the user always exists.

process reader \in Readers
variables user = Empty;   \* the local `user` in getUser
begin
  \*   const cached = await this.cache.get(id);
  \*   if (cached) return cached;
  \*   const user = await this.db.get(id);
  \*   if (user) await this.cache.set(id, user);
  Read: skip;
end process;

process writer \in Writers
begin
  \*   await this.db.put(user);       (writes the value `self`)
  \*   await this.cache.delete(user.id);
  Write: skip;
end process;
end algorithm *)
\* BEGIN TRANSLATION (chksum(pcal) = "3d8472d8" /\ chksum(tla) = "7635d89")
VARIABLES pc, db, cache

(* define statement *)
AllDone == \A p \in Readers \cup Writers : pc[p] = "Done"


CacheOK == AllDone => TRUE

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
              /\ TRUE
              /\ pc' = [pc EXCEPT ![self] = "Done"]
              /\ UNCHANGED << db, cache, user >>

reader(self) == Read(self)

Write(self) == /\ pc[self] = "Write"
               /\ TRUE
               /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ UNCHANGED << db, cache, user >>

writer(self) == Write(self)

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
