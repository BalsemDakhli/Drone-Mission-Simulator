Class {
	#name : 'GraphFleetAdapter',
	#superclass : 'FleetPort',
	#instVars : [
		'scenario',
		'actorsByDrone',
		'gantt'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'instance creation' }
GraphFleetAdapter class >> on: aScenario [

    ^ self new
        scenario: aScenario;
        yourself

]

{ #category : 'as yet unclassified' }
GraphFleetAdapter >> actorForDrone: aDrone [

    ^ actorsByDrone at: aDrone ifAbsent: [ nil ]

]

{ #category : 'accessing' }
GraphFleetAdapter >> actorsByDrone [

    ^ actorsByDrone

]

{ #category : 'as yet unclassified' }
GraphFleetAdapter >> assignBestOfferFor: aTask [

    | selectedDrone selectedActor |

    selectedDrone := self bestOfferFor: aTask.

    selectedDrone ifNil: [
        self error: 'No eligible drone available for task'
    ].

    selectedActor := actorsByDrone
        at: selectedDrone payload
        ifAbsent: [
            self error: 'No actor registered for selected drone'
        ].

    ^ self
        confirmAssignment: aTask
        to: selectedActor

]

{ #category : 'accessing' }
GraphFleetAdapter >> bestOfferFor: aTask [

    | offers best |

    offers := self offersFor: aTask.

    offers isEmpty ifTrue: [
        ^ nil
    ].

    best := offers first.

    offers allButFirst do: [ :node |

        ((node payload energy > best payload energy)
            or: [
                node payload energy = best payload energy
                and: [
                    node id asString < best id asString
                ]
            ]) ifTrue: [
                best := node
            ]
    ].

    ^ best

]

{ #category : 'as yet unclassified' }
GraphFleetAdapter >> completionFor: anActor [

    | drone |

    drone := actorsByDrone keys
        detect: [ :candidate |
            (actorsByDrone at: candidate) == anActor
        ]
        ifNone: [
            self error: 'No drone registered for this actor'
        ].

    drone completeMission.

    ^ drone

]

{ #category : 'as yet unclassified' }
GraphFleetAdapter >> completionFor: anActor at: aDate [

    | drone task |

    drone := actorsByDrone keys
        detect: [ :candidate |
            (actorsByDrone at: candidate) == anActor
        ]
        ifNone: [
            self error: 'No drone registered for this actor'
        ].

    anActor tasks isEmpty ifTrue: [
        self error: 'Actor has no assigned task'
    ].

    task := anActor tasks last.

    (task startDate notNil and: [
        aDate notNil and: [ aDate < task startDate ]
    ]) ifTrue: [
        self error: 'Completion date cannot precede task start'
    ].

    drone completeMission.

    task actualEnd: aDate.

    ^ task

]

{ #category : 'as yet unclassified' }
GraphFleetAdapter >> confirmAssignment: aTask to: anActor [

    | drone offerNode droneMission |

    "1. Prevent duplicate task assignment"

    (actorsByDrone values anySatisfy: [ :registeredActor |
        registeredActor tasks includes: aTask
    ]) ifTrue: [
        self error: 'Task is already assigned'
    ].

    "2. Check task readiness"

    aTask isReady ifFalse: [
        self error: 'Task is not ready: predecessors incomplete or late'
    ].

    "3. Find registered drone"

    drone := actorsByDrone keys
        detect: [ :candidate |
            (actorsByDrone at: candidate) == anActor
        ]
        ifNone: [
            self error: 'No drone registered for this actor'
        ].

    "4. Check drone eligibility"

    offerNode := (self offersFor: aTask)
        detect: [ :node |
            node payload == drone
        ]
        ifNone: [
            self error: 'Drone is not eligible for this task'
        ].

    "5. Check required energy"

    (aTask requiredEnergy <= 0) ifTrue: [
        self error: 'Invalid required energy'
    ].

    (drone energy < aTask requiredEnergy) ifTrue: [
        self error: 'Not enough energy'
    ].

    "6. Create mission"

    droneMission := DroneMission new.

    droneMission id: aTask name.
    droneMission requiredSkills: aTask requiredSkills.
    droneMission requiredEnergy: aTask requiredEnergy.

    droneMission isValid ifFalse: [
        self error: 'Invalid drone mission'
    ].

    "7. Assign mission"

    drone assignMission: droneMission.

    "8. Consume energy"

    drone consumeEnergy: aTask requiredEnergy.

    "9. Register task"

    anActor addTask: aTask.

    "10. Synchronize Gantt"

    gantt ifNotNil: [
        gantt addTask: aTask
    ].

    ^ droneMission

]

{ #category : 'accessing' }
GraphFleetAdapter >> gantt [

    ^ gantt
]

{ #category : 'accessing' }
GraphFleetAdapter >> gantt: aGantt [

    self assert: aGantt notNil.

    gantt := aGantt.

    ^ self
]

{ #category : 'initialization' }
GraphFleetAdapter >> initialize [

    super initialize.

    actorsByDrone := IdentityDictionary new.
    gantt := nil.
]

{ #category : 'as yet unclassified' }
GraphFleetAdapter >> offersFor: aTask [

    | responses offers |

    responses := ElectionPolicy new
        collectResponsesFrom: scenario.

    offers := OrderedCollection new.

    responses do: [ :response |

        | node drone |

        node := response first.
        drone := node payload.

        (drone isEligible and: [
            drone isAvailable
        ]) ifTrue: [

            (drone energy >= aTask requiredEnergy) ifTrue: [

                (aTask requiredSkills
                    allSatisfy: [ :skill |
                        drone hasSkill: skill
                    ]) ifTrue: [

                    (offers includes: node) ifFalse: [
                        offers add: node
                    ]
                ]
            ]
        ]
    ].

    ^ offers

]

{ #category : 'as yet unclassified' }
GraphFleetAdapter >> registerActor: anActor forDrone: aDrone [

    actorsByDrone at: aDrone put: anActor.

    gantt ifNotNil: [
        gantt addActor: anActor
    ].

    ^ anActor
]

{ #category : 'accessing' }
GraphFleetAdapter >> scenario [

    ^ scenario

]

{ #category : 'accessing' }
GraphFleetAdapter >> scenario: aScenario [

    scenario := aScenario

]
