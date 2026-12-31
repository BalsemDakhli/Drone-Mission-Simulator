Class {
	#name : 'Vertice',
	#superclass : 'Object',
	#instVars : [
		'source',
		'destination',
		'clause',
		'behavior',
		'payload'
	],
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'as yet unclassified' }
Vertice class >> clause: aBloc behavior: anotherBloc [

    ^ self new
        clause: aBloc;
        behavior: anotherBloc;
        yourself

]

{ #category : 'accessing' }
Vertice >> behavior [

    ^ behavior

]

{ #category : 'accessing' }
Vertice >> behavior: anObject [

    behavior := anObject

]

{ #category : 'accessing' }
Vertice >> clause [

    ^ clause

]

{ #category : 'accessing' }
Vertice >> clause: anObject [

    clause := anObject

]

{ #category : 'initialization' }
Vertice >> close [

    self clause: [ :node | false ]

]

{ #category : 'accessing' }
Vertice >> destination [

    ^ destination

]

{ #category : 'as yet unclassified' }
Vertice >> evaluateClause [

    ^ self clause value: self source

]

{ #category : 'testing' }
Vertice >> isOpen [

    ^ self evaluateClause

]

{ #category : 'instance creation' }
Vertice >> open [

    self clause: [ :node | true ]

]

{ #category : 'accessing' }
Vertice >> payload [

    ^ payload

]

{ #category : 'accessing' }
Vertice >> payload: anObject [

    payload := anObject

]

{ #category : 'accessing' }
Vertice >> source [

    ^ source

]

{ #category : 'as yet unclassified' }
Vertice >> source: aNode destination: anotherNode [

    source := aNode.
    destination := anotherNode

]
