Class {
	#name : 'FakeFleetPort',
	#superclass : 'Object',
	#instVars : [
		'lastTask',
		'lastActor',
		'lastDate'
	],
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'as yet unclassified' }
FakeFleetPort >> completionFor: aTask at: aDate [

    lastTask := aTask.
    lastDate := aDate.
    ^ aDate
]

{ #category : 'as yet unclassified' }
FakeFleetPort >> confirmAssignment: aTask to: anActor [

    lastTask := aTask.
    lastActor := anActor.
    ^ anActor
]

{ #category : 'accessing' }
FakeFleetPort >> lastActor [
    ^ lastActor


]

{ #category : 'accessing' }
FakeFleetPort >> lastDate [

    ^ lastDate
]

{ #category : 'accessing' }
FakeFleetPort >> lastTask [
    ^ lastTask

]

{ #category : 'as yet unclassified' }
FakeFleetPort >> offersFor: aTask [

    lastTask := aTask.
    ^ #()
]
