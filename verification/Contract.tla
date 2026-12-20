---- MODULE Contract ----
\* sync: ab4042a111ac9606f458e83e0182435ef7006a99
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@ab4042a
\* anchor accepted: verification/model.k:5@ab4042a
\* anchor post: verification/model.k:5@ab4042a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,5,6,7,8,9,10,11,12,13,14}
Observed == {1,2,3,4,5,6,7,8,9,10,11,12,13,14}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@ab4042a
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
