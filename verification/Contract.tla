---- MODULE Contract ----
\* sync: 684a70fc78d5679844325cb22fb2b6df01da9ca5
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@684a70f
\* anchor accepted: verification/model.k:5@684a70f
\* anchor post: verification/model.k:5@684a70f
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1}
Observed == {1}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@684a70f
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
