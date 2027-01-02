Class {
	#name : 'MyTask',
	#superclass : 'Object',
	#instVars : [
		'name',
		'startDate',
		'endDate',
		'actualEnd',
		'predecessors',
		'successors',
		'properties',
		'requiredSkills',
		'requiredEnergy'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'as yet unclassified' }
MyTask class >> name: aName start: aStart end: anEnd [

    ^ self new
        name: aName;
        startDate: aStart;
        endDate: anEnd;
        yourself

]

{ #category : 'comparing' }
MyTask >> = anotherTask [

    self class = anotherTask class ifFalse: [
        ^ false
    ].

    ^ self name = anotherTask name

]

{ #category : 'accessing' }
MyTask >> actualEnd [

    ^ actualEnd

]

{ #category : 'accessing' }
MyTask >> actualEnd: aDate [

    (startDate notNil and: [
        aDate notNil and: [ aDate < startDate ]
    ]) ifTrue: [
        self error: 'actualEnd cannot be before startDate'
    ].

    actualEnd := aDate

]

{ #category : 'adding' }
MyTask >> addSuccessor: aTask [

    | visited queue current |

    aTask == self ifTrue: [
        self error: 'A task cannot depend on itself'
    ].

    (successors includes: aTask) ifTrue: [
        self error: 'Successor already exists'
    ].

    visited := OrderedCollection new.
    queue := OrderedCollection with: aTask.

    [ queue isEmpty ] whileFalse: [

        current := queue removeFirst.

        current == self ifTrue: [
            self error: 'Circular dependency detected'
        ].

        (visited includes: current) ifFalse: [

            visited add: current.

            current successors do: [ :each |

                ((visited includes: each) not
                    and: [ (queue includes: each) not ])
                    ifTrue: [
                        queue add: each
                    ]
            ]
        ]
    ].

    successors add: aTask.
    aTask predecessors add: self.

    ^ aTask

]

{ #category : 'private - announcing' }
MyTask >> announceChange [

    | gantt |

    properties ifNil: [ ^ self ].

    gantt := properties at: #gantt ifAbsent: [ nil ].

    gantt ifNotNil: [
        (gantt respondsTo: #announceChange)
            ifTrue: [ gantt announceChange ]
    ]

]

{ #category : 'accessing' }
MyTask >> duration [

    ^ self endDate - self startDate

]

{ #category : 'accessing' }
MyTask >> endDate [

    ^ endDate

]

{ #category : 'accessing' }
MyTask >> endDate: aDate [

    aDate ifNil: [
        self error: 'End date cannot be nil'
    ].

    (startDate notNil and: [ aDate < startDate ]) ifTrue: [
        self error: 'End date cannot be before start date'
    ].

    endDate := aDate.

    ^ self

]

{ #category : 'initialization' }
MyTask >> initialize [

    super initialize.

    predecessors := OrderedCollection new.
    successors := OrderedCollection new.
    properties := Dictionary new.
    requiredSkills := OrderedCollection new.
    requiredEnergy := 0

]

{ #category : 'testing' }
MyTask >> isReady [

    startDate ifNil: [
        ^ false
    ].

    ^ predecessors allSatisfy: [ :each |
        each actualEnd notNil and: [
            each actualEnd <= startDate
        ]
    ]

]

{ #category : 'accessing' }
MyTask >> name [

    ^ name

]

{ #category : 'accessing' }
MyTask >> name: aString [

    name := aString

]

{ #category : 'accessing' }
MyTask >> predecessors [

    ^ predecessors

]

{ #category : 'accessing' }
MyTask >> predecessors: aCollection [

    predecessors := aCollection
]

{ #category : 'accessing' }
MyTask >> propertyAt: aKey put: aValue [

    properties ifNil: [
        properties := Dictionary new
    ].

    ^ properties at: aKey put: aValue

]

{ #category : 'accessing' }
MyTask >> requiredEnergy [

    ^ requiredEnergy

]

{ #category : 'accessing' }
MyTask >> requiredEnergy: anAmount [

    anAmount < 0 ifTrue: [
        self error: 'Required energy cannot be negative'
    ].

    requiredEnergy := anAmount

]

{ #category : 'accessing' }
MyTask >> requiredSkills [

    ^ requiredSkills

]

{ #category : 'accessing' }
MyTask >> requiredSkills: aCollection [

    requiredSkills := aCollection asOrderedCollection

]

{ #category : 'accessing' }
MyTask >> startDate [

    ^ startDate

]

{ #category : 'accessing' }
MyTask >> startDate: aDate [

    aDate ifNil: [
        self error: 'Start date cannot be nil'
    ].

    (endDate notNil and: [ aDate > endDate ]) ifTrue: [
        self error: 'Start date cannot be after end date'
    ].

    startDate := aDate.

    ^ self

]

{ #category : 'accessing' }
MyTask >> successors [

    ^ successors

]

{ #category : 'accessing' }
MyTask >> successors: aCollection [

    successors := aCollection
]
