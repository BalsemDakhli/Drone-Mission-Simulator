Class {
	#name : 'MissionEvent',
	#superclass : 'Object',
	#instVars : [
		'date',
		'source',
		'destination',
		'payload',
		'activation',
		'result'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'accessing' }
MissionEvent >> activation [
    ^ activation

]

{ #category : 'accessing' }
MissionEvent >> activation: aBlock [
    activation := aBlock

]

{ #category : 'accessing' }
MissionEvent >> date [
    ^ date

]

{ #category : 'accessing' }
MissionEvent >> date: aDate [
    date := aDate
]

{ #category : 'accessing' }
MissionEvent >> destination [
    ^ destination
]

{ #category : 'accessing' }
MissionEvent >> destination: aNode [
    destination := aNode

]

{ #category : 'executing' }
MissionEvent >> execute [

    result := activation value: payload.
    ^ result
]

{ #category : 'accessing' }
MissionEvent >> payload [
    ^ payload
]

{ #category : 'accessing' }
MissionEvent >> payload: anObject [
    payload := anObject
]

{ #category : 'accessing' }
MissionEvent >> result [
    ^ result
]

{ #category : 'accessing' }
MissionEvent >> result: aResult [
    result := aResult
]

{ #category : 'accessing' }
MissionEvent >> source [
    ^ source
]

{ #category : 'accessing' }
MissionEvent >> source: aNode [
    source := aNode
]
