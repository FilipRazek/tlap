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

\* TODO (ex 2): define the invariant here.

process reader \in Readers
\* TODO (ex 1): local variables, if any.
begin
  \* TODO (ex 1): model getUser. One label per atomic step.
  Read: skip;
end process;

process writer \in Writers
begin
  \* TODO (ex 1): model updateUser. One label per atomic step.
  Write: skip;
end process;
end algorithm *)
\* BEGIN TRANSLATION (chksum(pcal) = "b86302f" /\ chksum(tla) = "546b32c4")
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
               /\ TRUE
               /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ UNCHANGED << db, cache >>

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
