Class {
	#name : 'MissionMemento',
	#superclass : 'Object',
	#instVars : [
		'currentTime',
		'stepNumber',
		'pendingEvents',
		'trace',
		'completedTasks'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'accessing' }
MissionMemento >> completedTasks [
    ^ completedTasks
]

{ #category : 'accessing' }
MissionMemento >> completedTasks: aCollection [
    completedTasks := aCollection
]

{ #category : 'accessing' }
MissionMemento >> currentTime [
    ^ currentTime
]

{ #category : 'accessing' }
MissionMemento >> currentTime: aNumber [
    currentTime := aNumber
]

{ #category : 'accessing' }
MissionMemento >> pendingEvents [
    ^ pendingEvents
]

{ #category : 'accessing' }
MissionMemento >> pendingEvents: aCollection [
    pendingEvents := aCollection
]

{ #category : 'accessing' }
MissionMemento >> stepNumber [
    ^ stepNumber
]

{ #category : 'accessing' }
MissionMemento >> stepNumber: aNumber [
    stepNumber := aNumber
]

{ #category : 'accessing' }
MissionMemento >> trace [
    ^ trace
]

{ #category : 'accessing' }
MissionMemento >> trace: aCollection [
    trace := aCollection
]
