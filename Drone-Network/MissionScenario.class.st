Class {
	#name : 'MissionScenario',
	#superclass : 'Object',
	#instVars : [
		'graph',
		'orchestrator',
		'electedLeader'
	],
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'as yet unclassified' }
MissionScenario >> createDroneNode: anId energy: aNumber skills: aCollection [

    | drone node |

    drone := Drone new.

    drone energy: aNumber.
    drone skills: aCollection.
    drone eligible: true.
    drone state: #available.

    node := GraphNode new.
    node id: anId.
    node payload: drone.

    graph addNode: node.

    ^ node

]

{ #category : 'as yet unclassified' }
MissionScenario >> droneNodes [

    ^ graph nodes select: [ :node |
        node ~~ orchestrator
    ]

]

{ #category : 'accessing' }
MissionScenario >> electedLeader [

    ^ electedLeader
]

{ #category : 'accessing' }
MissionScenario >> electedLeader: aLeader [

    electedLeader := aLeader
]

{ #category : 'election' }
MissionScenario >> finalizeElectionWith: aLeader [

    self assert: aLeader notNil.
    self assert: (self droneNodes includes: aLeader).

    electedLeader := aLeader.

    graph removeNode: orchestrator.

    ^ electedLeader


]

{ #category : 'accessing' }
MissionScenario >> graph [

    ^ graph
]

{ #category : 'accessing' }
MissionScenario >> graph: aGraph [

    graph := aGraph
]

{ #category : 'initialization' }
MissionScenario >> initialize [

    | a b c d e |

    super initialize.

    graph := Graph new.

    orchestrator := GraphNode new.
    orchestrator id: #O.

    graph addNode: orchestrator.

    a := self
        createDroneNode: #A
        energy: 2
        skills: #(S).

    b := self
        createDroneNode: #B
        energy: 4
        skills: #(T H).

    c := self
        createDroneNode: #C
        energy: 4
        skills: #(T P).

    d := self
        createDroneNode: #D
        energy: 4
        skills: #(P V).

    e := self
        createDroneNode: #E
        energy: 5
        skills: #(H V).

    graph connectBidirectional: orchestrator to: a.
    graph connectBidirectional: a to: b.
    graph connectBidirectional: a to: c.
    graph connectBidirectional: b to: d.
    graph connectBidirectional: c to: d.
    graph connectBidirectional: d to: e

]

{ #category : 'accessing' }
MissionScenario >> nodeAt: anId [

    ^ graph nodes
        detect: [ :node | node id = anId ]
        ifNone: [ nil ]

]

{ #category : 'accessing' }
MissionScenario >> orchestrator [

    ^ orchestrator
]

{ #category : 'accessing' }
MissionScenario >> orchestrator: aNode [

    orchestrator := aNode
]
