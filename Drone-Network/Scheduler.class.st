Class {
	#name : 'Scheduler',
	#superclass : 'Object',
	#instVars : [
		'graph',
		'round'
	],
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'as yet unclassified' }
Scheduler >> computeProposalsFrom: snapshot [

    | proposals |

    proposals := Dictionary new.

    graph nodes do: [ :node |
        proposals
            at: node
            put: (node computeNextFrom: snapshot)
    ].

    ^ proposals

]

{ #category : 'as yet unclassified' }
Scheduler >> electLeaders [

    ^ DistributedLeaderElection new
        leaderIdsFrom: graph

]

{ #category : 'accessing' }
Scheduler >> graph [
    ^ graph
]

{ #category : 'accessing' }
Scheduler >> graph: aGraph [
    graph := aGraph
]

{ #category : 'initialization' }
Scheduler >> initialize [
    super initialize.
    round := 0

]

{ #category : 'testing' }
Scheduler >> isLeader: aNode [

    ^ self electLeaders includes: aNode id

]

{ #category : 'as yet unclassified' }
Scheduler >> leaderGroups [

    ^ DistributedLeaderElection new
        groupsByLeaderFrom: graph

]

{ #category : 'as yet unclassified' }
Scheduler >> numberOfLeaders [

    ^ self electLeaders size

]

{ #category : 'stepping' }
Scheduler >> parallelStep [

    | nodes snapshot proposals proposalsMutex barrier completed |

    nodes := graph nodes asArray.

    nodes isEmpty ifTrue: [ ^ self ].

    "Phase 1 : Snapshot"
    snapshot := self takeSnapshot.

    "Structures partagees"
    proposals := Dictionary new.
    proposalsMutex := Semaphore forMutualExclusion.

    "Barriere pour tous les drones"
    barrier := Barrier for: nodes size.

    "Signal de fin pour le Scheduler"
    completed := Semaphore new.

    "Phase 2 : Calcul parallele"
    nodes do: [ :node |

        [
            | proposal |

            proposal := node computeNextFrom: snapshot.

            proposalsMutex critical: [
                proposals at: node put: proposal
            ].

            "Phase 3 : Premiere synchronisation"
            barrier arriveAndWait.

            "Phase 4 : Publication"
            node state: (proposals at: node).

            "Phase 5 : Deuxieme synchronisation"
            barrier arriveAndWait.

            completed signal.

        ] fork.
    ].

    "Attendre la fin de tous les processus"
    nodes size timesRepeat: [
        completed wait
    ].

    round := round + 1.

    ^ self

]

{ #category : 'as yet unclassified' }
Scheduler >> publishProposals: proposals [

    graph nodes do: [ :node |
        node state: (proposals at: node)
    ].

    ^ self

]

{ #category : 'accessing' }
Scheduler >> round [
    ^ round
]

{ #category : 'stepping' }
Scheduler >> step [

    | snapshot proposals |

    "Phase 1 : Snapshot"
    snapshot := self takeSnapshot.

    "Phase 2 : Calcul"
    proposals := self computeProposalsFrom: snapshot.

    "Phase 3 : Synchronisation"
    "Tous les calculs sont termines."

    "Phase 4 : Publication"
    self publishProposals: proposals.

    round := round + 1.

    ^ self

]

{ #category : 'accessing' }
Scheduler >> takeSnapshot [

    | snapshot |

    snapshot := Dictionary new.

    graph nodes do: [ :node |
        snapshot at: node put: node state
    ].

    ^ snapshot

]
