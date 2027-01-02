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

    | selected |

    selected := self bestOfferFor: aTask.

    selected ifNil: [
        self error: 'No suitable drone offer'
    ].

    selected payload assignMission: aTask.

    ^ selected

]

{ #category : 'accessing' }
GraphFleetAdapter >> bestOfferFor: aTask [

    | offers selected |

    offers := self offersFor: aTask.

    offers isEmpty ifTrue: [
        ^ nil
    ].

    selected := offers first.

    offers do: [ :node |
        node payload energy > selected payload energy ifTrue: [
            selected := node
        ].
    ].

    ^ selected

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

    | drone |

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

    drone completeMission.

    ^ anActor tasks last
        actualEnd: aDate
]

{ #category : 'as yet unclassified' }
GraphFleetAdapter >> confirmAssignment: aTask to: anActor [

    | drone droneMission |

    (actorsByDrone values anySatisfy: [ :registeredActor |
        registeredActor tasks includes: aTask
    ]) ifTrue: [
        self error: 'Task is already assigned'
    ].

    aTask isReady ifFalse: [
        self error: 'Task is not ready'
    ].

    drone := actorsByDrone keys
        detect: [ :candidate |
            (actorsByDrone at: candidate) == anActor
        ]
        ifNone: [
            self error: 'No drone registered for this actor'
        ].

    (self offersFor: aTask)
        detect: [ :node |
            node payload == drone
        ]
        ifNone: [
            self error: 'Drone is not eligible for this task'
        ].

    droneMission := DroneMission new.
    droneMission id: aTask name.
    droneMission requiredSkills: aTask requiredSkills.
    droneMission requiredEnergy: aTask requiredEnergy.

    droneMission isValid ifFalse: [
        self error: 'Invalid drone mission'
    ].

    "Energy is consumed exactly once by assignMission:"

    drone assignMission: droneMission.

    anActor addTask: aTask.

    gantt ifNotNil: [
        (gantt tasks includes: aTask) ifFalse: [
            gantt addTask: aTask
        ]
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

    | reachable offers leader |

    leader := scenario electedLeader.

    leader ifNil: [
        self error: 'No elected leader'
    ].

    reachable := scenario graph
        reachableNodesFrom: leader.

    offers := OrderedCollection new.

    reachable do: [ :node |

        | drone |

        node == scenario orchestrator ifFalse: [

            drone := node payload.

            (drone isEligible
                and: [ drone isAvailable
                and: [ drone energy >= aTask requiredEnergy
                and: [
                    aTask requiredSkills
                        allSatisfy: [ :skill |
                            drone hasSkill: skill
                        ]
                ] ] ]) ifTrue: [

                offers add: node.
            ].
        ].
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
