Class {
	#name : 'Graph',
	#superclass : 'Object',
	#instVars : [
		'nodes'
	],
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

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

{ #category : 'removing' }
Graph >> removeNode: aNode [

    (self includesNode: aNode) ifFalse: [
        ^ self
    ].

    "Supprimer les arcs entrants"
    aNode incoming copy do: [ :source |
        source removeNeighbor: aNode
    ].

    "Supprimer les arcs sortants"
    aNode outgoing copy do: [ :target |
        aNode removeNeighbor: target
    ].

    "Supprimer le noeud du graphe"
    nodes remove: aNode.

    ^ self

]
