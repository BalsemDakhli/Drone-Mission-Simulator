Class {
	#name : 'Graph',
	#superclass : 'Object',
	#instVars : [
		'nodes',
		'vertices'
	],
	#classInstVars : [
		'nodes',
		'vertices'
	],
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'vertices' }
Graph >> activableVertices [

    ^ self vertices select: [
        :arc | arc evaluateClause
    ]

]

{ #category : 'as yet unclassified' }
Graph >> activeNeighborsOf: aNode [

    ^ (self activeOutgoingVerticesFrom: aNode)
        collect: [ :arc | arc destination ]

]

{ #category : 'as yet unclassified' }
Graph >> activeOutgoingVerticesFrom: aNode [

    ^ self vertices select: [ :arc |

        arc source == aNode and: [
            arc evaluateClause
        ]
    ]

]

{ #category : 'as yet unclassified' }
Graph >> activePathFrom: sourceNode to: targetNode [

    | queue visited current path neighbor newPath |

    self assert: (self nodes includes: sourceNode).
    self assert: (self nodes includes: targetNode).

    queue := OrderedCollection new.
    visited := Set new.

    queue add: (OrderedCollection with: sourceNode).
    visited add: sourceNode.

    [ queue isEmpty ] whileFalse: [

        path := queue removeFirst.
        current := path last.

        current == targetNode ifTrue: [
            ^ path
        ].

        (self activeNeighborsOf: current)
            do: [ :each |

                neighbor := each.

                (visited includes: neighbor) ifFalse: [

                    visited add: neighbor.

                    newPath := path copy.
                    newPath add: neighbor.

                    queue add: newPath
                ]
            ]
    ].

    ^ nil

]

{ #category : 'adding' }
Graph >> addNode: aNode [

    aNode ifNil: [
        self error: 'Node cannot be nil'
    ].

    (nodes includes: aNode) ifTrue: [
        ^ self
    ].

    nodes add: aNode.
    ^ self
]

{ #category : 'connections' }
Graph >> addVertice: aVertice [

    self assert: (self nodes includes: aVertice source).
    self assert: (self nodes includes: aVertice destination).

    (self containsVertice: aVertice) ifFalse: [
        self vertices add: aVertice
    ]

]

{ #category : 'testing' }
Graph >> canReach: targetNode from: sourceNode [

    ^ (self reachableNodesFrom: sourceNode)
        includes: targetNode

]

{ #category : 'connections' }
Graph >> closeLinkBetween: aNode and: anotherNode [

    self vertices do: [ :arc |

        ((arc source == aNode and: [
            arc destination == anotherNode ])
        or: [
            arc source == anotherNode and: [
                arc destination == aNode ]
        ]) ifTrue: [
            arc close
        ]
    ]

]

{ #category : 'as yet unclassified' }
Graph >> connect: sourceNode to: targetNode [

    (self includesNode: sourceNode) ifFalse: [
        self error: 'Source node does not belong to graph'
    ].

    (self includesNode: targetNode) ifFalse: [
        self error: 'Target node does not belong to graph'
    ].

    sourceNode = targetNode ifTrue: [
        self error: 'Self connection is forbidden'
    ].

    (self
        hasPathFrom: targetNode
        to: sourceNode) ifTrue: [
            self error: 'Connection would create a cycle'
    ].

    sourceNode addNeighbor: targetNode.

    ^ self

]

{ #category : 'connections' }
Graph >> connect: aNode to: anotherNode using: aVertice [

    self assert: (self nodes includes: aNode).
    self assert: (self nodes includes: anotherNode).

    aVertice source: aNode destination: anotherNode.

    (aNode outgoing includes: anotherNode) ifFalse: [
        aNode outgoing add: anotherNode
    ].

    (anotherNode incoming includes: aNode) ifFalse: [
        anotherNode incoming add: aNode
    ].

    self addVertice: aVertice.

    ^ aVertice

]

{ #category : 'connections' }
Graph >> connectBidirectional: aNode to: anotherNode [

    | forward backward |

    forward := Vertice
        clause: [ :node | true ]
        behavior: [ :value | value ].

    backward := Vertice
        clause: [ :node | true ]
        behavior: [ :value | value ].

    self connect: aNode to: anotherNode using: forward.

    self connect: anotherNode to: aNode using: backward.

    ^ { forward. backward }

]

{ #category : 'as yet unclassified' }
Graph >> containsVertice: aVertice [

    ^ self vertices includes: aVertice

]

{ #category : 'testing' }
Graph >> hasPathFrom: startNode to: targetNode [

    | visited |

    visited := Set new.

    ^ self
        hasPathFrom: startNode
        to: targetNode
        visited: visited

]

{ #category : 'testing' }
Graph >> hasPathFrom: currentNode to: targetNode visited: visited [

    currentNode = targetNode ifTrue: [
        ^ true
    ].

    (visited includes: currentNode) ifTrue: [
        ^ false
    ].

    visited add: currentNode.

    currentNode outgoing do: [ :neighbor |
        (self
            hasPathFrom: neighbor
            to: targetNode
            visited: visited) ifTrue: [
                ^ true
            ]
    ].

    ^ false

]

{ #category : 'testing' }
Graph >> includesNode: aNode [
    ^ nodes includes: aNode
]

{ #category : 'initialization' }
Graph >> initialize [
    super initialize.
    nodes := OrderedCollection new
    
]

{ #category : 'accessing' }
Graph >> nodes [
    ^ nodes
]

{ #category : 'accessing' }
Graph >> nodes: aCollection [
    nodes := aCollection
]

{ #category : 'as yet unclassified' }
Graph >> openLinkBetween: aNode and: anotherNode [

    self vertices do: [ :arc |

        ((arc source == aNode and: [
            arc destination == anotherNode ])
        or: [
            arc source == anotherNode and: [
                arc destination == aNode ]
        ]) ifTrue: [
            arc open
        ]
    ]

]

{ #category : 'as yet unclassified' }
Graph >> reachableNodesFrom: aNode [

    | visited queue current |

    self assert: (self nodes includes: aNode).

    visited := OrderedCollection new.
    queue := OrderedCollection new.

    visited add: aNode.
    queue add: aNode.

    [ queue isEmpty ] whileFalse: [

        current := queue removeFirst.

        (self activeNeighborsOf: current)
            do: [ :neighbor |

                (visited includes: neighbor) ifFalse: [

                    visited add: neighbor.
                    queue add: neighbor
                ]
            ]
    ].

    ^ visited

]

{ #category : 'connections' }
Graph >> removeNode: aNode [

    (self nodes includes: aNode) ifFalse: [
        ^ self
    ].

    (self vertices select: [ :arc |
        arc source == aNode
            or: [ arc destination == aNode ]
    ]) do: [ :arc |

        arc source outgoing
            remove: arc destination
            ifAbsent: [].

        arc destination incoming
            remove: arc source
            ifAbsent: [].

        self vertices remove: arc
    ].

    self nodes remove: aNode.

    ^ aNode

]

{ #category : 'as yet unclassified' }
Graph >> vertexFrom: aNode to: anotherNode [

    ^ self vertices
        detect: [ :arc |
            arc source == aNode and: [
                arc destination == anotherNode
            ]
        ]
        ifNone: [ nil ]

]

{ #category : 'accessing' }
Graph >> vertices [

    ^ vertices ifNil: [
        vertices := OrderedCollection new
    ]

]
