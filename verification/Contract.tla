---- MODULE Contract ----
\* sync: 75c86173c8669b168f45ac5d355c22dd0b206912
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@75c8617
\* anchor accepted: verification/model.k:5@75c8617
\* anchor post: verification/model.k:5@75c8617
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,21,22}
Observed == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,21,22}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@75c8617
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
