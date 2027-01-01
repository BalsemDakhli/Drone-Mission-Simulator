Class {
	#name : 'Gantt',
	#superclass : 'Object',
	#instVars : [
		'name',
		'actors',
		'tasks',
		'properties'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'instance creation' }
Gantt class >> named: aName [

    ^ self new
        name: aName;
        yourself

]

{ #category : 'as yet unclassified' }
Gantt >> actorNamed: aName [

    ^ actors detect: [ :each |
        each name = aName
    ] ifNone: [ nil ]

]

{ #category : 'accessing' }
Gantt >> actors [

    ^ actors

]

{ #category : 'adding' }
Gantt >> addActor: anActor [

    (actors includes: anActor) ifFalse: [
        actors add: anActor
    ].

    ^ anActor

]

{ #category : 'adding' }
Gantt >> addTask: aTask [

    (tasks includes: aTask) ifFalse: [
        tasks add: aTask
    ].

    aTask propertyAt: #gantt put: self.

    ^ aTask

]

{ #category : 'as yet unclassified' }
Gantt >> allPrecedences [

    | result |

    result := OrderedCollection new.

    tasks do: [ :each |
        each successors do: [ :next |
            result add: { each. next }
        ]
    ].

    ^ result

]

{ #category : 'private - announcing' }
Gantt >> announceChange [

    self announcer announce:
        (GanttChanged source: self)

]

{ #category : 'accessing' }
Gantt >> announcer [

    ^ self propertyAt: #announcer
        ifAbsentPut: [ Announcer new ]

]

{ #category : 'as yet unclassified' }
Gantt >> extendDurationOf: aTask by: aDelay [

    (tasks includes: aTask) ifFalse: [
        self error: 'Unknown task'
    ].

    aTask endDate: aTask endDate + aDelay.

    self announceChange.

    ^ aTask

]

{ #category : 'initialization' }
Gantt >> initialize [

    super initialize.

    name := ''.
    actors := OrderedCollection new.
    tasks := OrderedCollection new.
    properties := Dictionary new

]

{ #category : 'accessing' }
Gantt >> name [

    ^ name

]

{ #category : 'accessing' }
Gantt >> name: aName [

    name := aName

]

{ #category : 'accessing' }
Gantt >> propertyAt: aKey [

    ^ properties at: aKey

]

{ #category : 'accessing' }
Gantt >> propertyAt: aKey ifAbsentPut: aBlock [

    ^ properties at: aKey ifAbsentPut: aBlock

]

{ #category : 'accessing' }
Gantt >> propertyAt: aKey put: aValue [

    ^ properties at: aKey put: aValue

]

{ #category : 'as yet unclassified' }
Gantt >> taskNamed: aName [

    ^ tasks detect: [ :each |
        each name = aName
    ] ifNone: [ nil ]

]

{ #category : 'accessing' }
Gantt >> tasks [

    ^ tasks

]
