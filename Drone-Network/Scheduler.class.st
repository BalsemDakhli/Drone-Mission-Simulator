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
