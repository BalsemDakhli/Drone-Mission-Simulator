"
A Drone represents a physical drone participating
in the soil photography mission.

It owns its mission-related resources, energy,
position and operational capabilities.
"
Class {
	#name : 'Drone',
	#superclass : 'Object',
	#instVars : [
		'energy',
		'capacity',
		'resources',
		'state',
		'position',
		'mission'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'visiting' }
Drone >> acceptLeadership [

    ^ self isEligible

]

{ #category : 'as yet unclassified' }
Drone >> assignMission: aMission [

    aMission ifNil: [
        self error: 'Mission cannot be nil'
    ].

    aMission isValid ifFalse: [
        self error: 'Invalid mission'
    ].

    self isAvailable ifFalse: [
        self error: 'Drone is not available'
    ].

    (aMission requiredSkills
        allSatisfy: [ :skill | self hasSkill: skill ])
            ifFalse: [
                self error: 'Missing required skills'
            ].

    energy < aMission requiredEnergy ifTrue: [
        self error: 'Insufficient energy'
    ].

    energy := energy - aMission requiredEnergy.
    mission := aMission.
    state := #inMission.

    ^ self

]

{ #category : 'accessing' }
Drone >> capacity [
    ^ capacity
]

{ #category : 'accessing' }
Drone >> capacity: aNumber [
    aNumber <= 0 ifTrue: [
        self error: 'Capacity must be positive'
    ].

    aNumber < energy ifTrue: [
        self error: 'Capacity cannot be lower than current energy'
    ].

    capacity := aNumber

]

{ #category : 'transitions' }
Drone >> completeMission [

    self isInMission ifFalse: [
        self error: 'No active mission'
    ].

    mission := nil.
    self startReturning.

    ^ self

]

{ #category : 'as yet unclassified' }
Drone >> computeNextFrom: snapshot forNode: aNode [

    | total count |

    total := snapshot at: aNode.
    count := 1.

    aNode outgoing do: [ :neighbor |
        total := total + (snapshot at: neighbor).
        count := count + 1
    ].

    ^ total / count

]

{ #category : 'as yet unclassified' }
Drone >> consumeEnergy: anAmount [

    anAmount <= 0 ifTrue: [
        self error: 'Consumption must be positive'
    ].

    anAmount > energy ifTrue: [
        self error: 'Not enough energy'
    ].

    self energy: energy - anAmount.

    ^ energy

]

{ #category : 'as yet unclassified' }
Drone >> eligible: aBoolean [

    resources at: #eligible put: aBoolean

]

{ #category : 'accessing' }
Drone >> energy [
    ^ energy

]

{ #category : 'accessing' }
Drone >> energy: aNumber [
    aNumber < 0 ifTrue: [
        self error: 'Energy cannot be negative'
    ].

    aNumber > capacity ifTrue: [
        self error: 'Energy cannot exceed capacity'
    ].

    energy := aNumber

]

{ #category : 'transitions' }
Drone >> finishCharging [

    self isCharging ifFalse: [
        self error: 'Drone is not charging'
    ].

    self energy: capacity.

    state := #available.

    ^ self

]

{ #category : 'testing' }
Drone >> hasSkill: aSkill [

    ^ self skills includes: aSkill

]

{ #category : 'initialization' }
Drone >> initialize [
    super initialize.
    energy := 100.
    capacity := 100.
    resources := Dictionary new.
    state := #available.
    position := 0@0.
    
]

{ #category : 'testing' }
Drone >> isAvailable [

    ^ state = #available

]

{ #category : 'testing' }
Drone >> isCharging [

    ^ state = #charging

]

{ #category : 'election' }
Drone >> isEligible [

    ^ resources
        at: #eligible
        ifAbsent: [ true ]

]

{ #category : 'testing' }
Drone >> isInMission [

    ^ state = #inMission

]

{ #category : 'testing' }
Drone >> isReturning [

    ^ state = #returning

]

{ #category : 'accessing' }
Drone >> mission [
    ^ mission
]

{ #category : 'accessing' }
Drone >> mission: aMission [
    mission := aMission
]

{ #category : 'path commands' }
Drone >> moveTo: aPoint [

    | distance dx dy |

    state = #inMission ifFalse: [
        self error: 'Drone must have an active mission'
    ].

    dx := aPoint x - position x.
    dy := aPoint y - position y.

    distance := ((dx * dx) + (dy * dy)) sqrt.

    distance = 0 ifTrue: [
        ^ self
    ].

    self consumeEnergy: distance.

    position := aPoint.

    ^ self

]

{ #category : 'accessing' }
Drone >> position [
    ^ position
]

{ #category : 'accessing' }
Drone >> position: aPoint [
    position := aPoint
]

{ #category : 'accessing' }
Drone >> resources [
    ^ resources
]

{ #category : 'accessing' }
Drone >> resources: aDictionary [
    resources := aDictionary
]

{ #category : 'skills' }
Drone >> skills [

    ^ resources
        at: #skills
        ifAbsentPut: [ Set new ]

]

{ #category : 'as yet unclassified' }
Drone >> skills: aCollection [

    resources at: #skills put: aCollection asSet

]

{ #category : 'transitions' }
Drone >> startCharging [

    self isReturning ifFalse: [
        self error: 'Drone is not returning'
    ].

    state := #charging.

    ^ self

]

{ #category : 'transitions' }
Drone >> startReturning [

    self isInMission ifFalse: [
        self error: 'Drone is not in mission'
    ].

    state := #returning.

    ^ self

]

{ #category : 'accessing' }
Drone >> state [
    ^ state
]

{ #category : 'accessing' }
Drone >> state: aSymbol [
    state := aSymbol
]
