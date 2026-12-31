Class {
	#name : 'GraphNode',
	#superclass : 'Object',
	#instVars : [
		'id',
		'payload',
		'incoming',
		'outgoing',
		'cluster'
	],
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'adding' }
GraphNode >> addNeighbor: anotherNode [

    anotherNode ifNil: [
        self error: 'Neighbor cannot be nil'
    ].

    anotherNode = self ifTrue: [
        self error: 'A node cannot be its own neighbor'
    ].

    (outgoing includes: anotherNode) ifTrue: [
        ^ self
    ].

    outgoing add: anotherNode.
    anotherNode incoming add: self.

    ^ self

]

{ #category : 'accessing' }
GraphNode >> cluster [
    ^ cluster
]

{ #category : 'accessing' }
GraphNode >> cluster: aCluster [
    cluster := aCluster
]

{ #category : 'as yet unclassified' }
GraphNode >> computeNextFrom: snapshot [

    ^ payload
        computeNextFrom: snapshot
        forNode: self

]

{ #category : 'reflective operations' }
GraphNode >> doesNotUnderstand: aMessage [

    (payload notNil and: [
        payload respondsTo: aMessage selector
    ]) ifTrue: [
        ^ aMessage sendTo: payload
    ].

    ^ super doesNotUnderstand: aMessage

]

{ #category : 'accessing' }
GraphNode >> id [
    ^ id
]

{ #category : 'accessing' }
GraphNode >> id: anId [
    id := anId
]

{ #category : 'accessing' }
GraphNode >> incoming [
    ^ incoming
]

{ #category : 'initialization' }
GraphNode >> initialize [
    super initialize.

    incoming := OrderedCollection new.
    outgoing := OrderedCollection new

]

{ #category : 'accessing' }
GraphNode >> outgoing [
    ^ outgoing
]

{ #category : 'accessing' }
GraphNode >> payload [
    ^ payload
]

{ #category : 'accessing' }
GraphNode >> payload: anObject [
    payload := anObject
]

{ #category : 'removing' }
GraphNode >> removeNeighbor: anotherNode [

    (outgoing includes: anotherNode) ifFalse: [
        ^ self
    ].

    outgoing remove: anotherNode.
    anotherNode incoming remove: self.

    ^ self

]
