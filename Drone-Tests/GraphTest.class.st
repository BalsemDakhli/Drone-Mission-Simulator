Class {
	#name : 'GraphTest',
	#superclass : 'TestCase',
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'tests' }
GraphTest >> testAddNode [

    | graph node |

    graph := Graph new.
    node := GraphNode new.

    graph addNode: node.

    self assert: graph nodes size equals: 1.
    self assert: (graph includesNode: node)

]

{ #category : 'tests' }
GraphTest >> testConnectNodes [

    | graph a b |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.

    graph addNode: a.
    graph addNode: b.

    graph connect: a to: b.

    self assert: (a outgoing includes: b).
    self assert: (b incoming includes: a)

]

{ #category : 'tests' }
GraphTest >> testRejectCycle [

    | graph a b c |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.
    c := GraphNode new.

    graph addNode: a.
    graph addNode: b.
    graph addNode: c.

    graph connect: a to: b.
    graph connect: b to: c.

    self
        should: [ graph connect: c to: a ]
        raise: Error

]
