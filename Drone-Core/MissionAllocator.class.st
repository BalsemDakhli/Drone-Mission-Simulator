Class {
	#name : 'MissionAllocator',
	#superclass : 'Object',
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'as yet unclassified' }
MissionAllocator >> allocate: aMission from: drones [

    | selectedDrone |

    selectedDrone :=
        self selectDroneFor: aMission from: drones.

    selectedDrone ifNil: [
        self error: 'No suitable drone available'
    ].

    selectedDrone assignMission: aMission.

    ^ selectedDrone

]

{ #category : 'as yet unclassified' }
MissionAllocator >> allocateTasks: tasks from: drones policy: aPolicy [

    | remaining contributors assignments |

    remaining := tasks asOrderedCollection copy.
    contributors := IdentitySet new.
    assignments := OrderedCollection new.

    [ remaining isEmpty ] whileFalse: [

        | ready progress |

        ready := remaining select: [ :task |
            task predecessors allSatisfy: [ :pred |
                assignments anySatisfy: [ :entry |
                    entry first == pred
                ]
            ]
        ].

        ready isEmpty ifTrue: [
            self error: 'Mission blocked by dependencies'
        ].

        progress := false.

        ready do: [ :task |

            | mission available selected |

            mission := self missionForTask: task.

            available := drones asOrderedCollection.

            aPolicy = #minimizeContributors ifTrue: [
                available := available sorted: [ :a :b |
                    (contributors includes: a)
                        and: [ (contributors includes: b) not ]
                ].
            ].

            selected := self
                selectDroneFor: mission
                from: available.

            selected ifNotNil: [
                assignments add: {
                    task.
                    selected
                }.

                contributors add: selected.
                remaining remove: task.
                progress := true.
            ].
        ].

        progress ifFalse: [
            self error: 'No suitable drone for remaining tasks'
        ].
    ].

    ^ assignments

]

{ #category : 'as yet unclassified' }
MissionAllocator >> contributorCountFor: assignments [

    | contributors |

    contributors := IdentitySet new.

    assignments do: [ :entry |
        contributors add: entry second
    ].

    ^ contributors size

]

{ #category : 'as yet unclassified' }
MissionAllocator >> makespanFor: assignments [

    | completionTimes droneAvailability makespan |

    completionTimes := IdentityDictionary new.
    droneAvailability := IdentityDictionary new.
    makespan := 0.

    assignments do: [ :entry |

        | task drone start finish |

        task := entry first.
        drone := entry second.

        start := task predecessors
            inject: 0
            into: [ :latest :pred |
                latest max: (
                    completionTimes at: pred ifAbsent: [
                        self error: 'Predecessor not scheduled'
                    ]
                )
            ].

        start := start max: (
            droneAvailability at: drone ifAbsent: [ 0 ]
        ).

        finish := start + task duration.

        completionTimes at: task put: finish.
        droneAvailability at: drone put: finish.

        makespan := makespan max: finish.
    ].

    ^ makespan

]

{ #category : 'as yet unclassified' }
MissionAllocator >> minimizeContributors: tasks from: drones [

    ^ self
        allocateTasks: tasks
        from: drones
        policy: #minimizeContributors
]

{ #category : 'as yet unclassified' }
MissionAllocator >> minimizeDuration: tasks from: drones [

    ^ self
        allocateTasks: tasks
        from: drones
        policy: #minimizeDuration
]

{ #category : 'as yet unclassified' }
MissionAllocator >> missionForTask: aTask [

    | mission |

    mission := DroneMission new.

    mission id: aTask name.
    mission requiredSkills: aTask requiredSkills.
    mission requiredEnergy: aTask requiredEnergy.

    mission isValid ifFalse: [
        self error: 'Invalid mission generated from task'
    ].

    ^ mission

]

{ #category : 'as yet unclassified' }
MissionAllocator >> selectDroneFor: aMission from: drones [

    aMission isValid ifFalse: [
        self error: 'Invalid mission'
    ].

    ^ drones
        detect: [ :aDrone |
            aDrone state = #available
                and: [
                    aDrone mission isNil
                        and: [
                            aDrone energy >=
                                aMission requiredEnergy
                                and: [
                                    aMission requiredSkills
                                        allSatisfy: [ :aSkill |
                                            aDrone hasSkill: aSkill
                                        ]
                                ]
                        ]
                ]
        ]
        ifNone: [ nil ]

]
