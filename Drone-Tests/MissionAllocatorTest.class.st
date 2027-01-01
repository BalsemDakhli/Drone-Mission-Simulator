Class {
	#name : 'MissionAllocatorTest',
	#superclass : 'TestCase',
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'tests' }
MissionAllocatorTest >> testAllocateMissionSuccessfully [

    | drone mission allocator selected |

    drone := Drone new.
    drone state: #available.
    drone energy: 20.
    drone skills: #(T H).

    mission := DroneMission new.
    mission id: #MissionAllocation.
    mission requiredSkills: #(T).
    mission requiredEnergy: 5.

    allocator := MissionAllocator new.

    selected := allocator
        allocate: mission
        from: { drone }.

    self assert: selected equals: drone.
    self assert: drone mission equals: mission.
    self assert: drone state equals: #inMission.
    self assert: drone energy equals: 20.

]

{ #category : 'tests' }
MissionAllocatorTest >> testAllocationFailsWithoutDrone [

    | mission allocator |

    mission := DroneMission new.
    mission id: #Mission1.
    mission requiredSkills: #().
    mission requiredEnergy: 5.

    allocator := MissionAllocator new.

    self
        should: [
            allocator allocate: mission from: #()
        ]
        raise: Error.

]

{ #category : 'tests' }
MissionAllocatorTest >> testNoSuitableDrone [

    | mission allocator result |

    mission := DroneMission new.
    mission id: #Mission1.
    mission requiredSkills: #().
    mission requiredEnergy: 5.

    allocator := MissionAllocator new.

    result := allocator
        selectDroneFor: mission
        from: #().

    self assert: result isNil.

]

{ #category : 'tests' }
MissionAllocatorTest >> testRejectBusyDrone [

    | drone mission allocator selected |

    drone := Drone new.

    drone state: #inMission.

    mission := DroneMission new.
    mission id: #Mission3.
    mission requiredSkills: #().
    mission requiredEnergy: 5.

    allocator := MissionAllocator new.

    selected := allocator
        selectDroneFor: mission
        from: { drone }.

    self assert: selected isNil.

]

{ #category : 'tests' }
MissionAllocatorTest >> testRejectDroneWithoutRequiredSkills [

    | drone mission allocator selected |

    drone := Drone new.
    drone state: #available.
    drone energy: 20.
    drone skills: #(H).

    mission := DroneMission new.
    mission id: #MissionSkills.
    mission requiredSkills: #(T).
    mission requiredEnergy: 5.

    allocator := MissionAllocator new.

    selected := allocator
        selectDroneFor: mission
        from: { drone }.

    self assert: selected isNil.

]

{ #category : 'tests' }
MissionAllocatorTest >> testRejectInsufficientEnergy [

    | drone mission allocator selected |

    drone := Drone new.

    drone energy: 3.
    drone state: #available.

    mission := DroneMission new.
    mission id: #Mission2.
    mission requiredSkills: #().
    mission requiredEnergy: 5.

    allocator := MissionAllocator new.

    selected := allocator
        selectDroneFor: mission
        from: { drone }.

    self assert: selected isNil.

]

{ #category : 'tests' }
MissionAllocatorTest >> testSelectAvailableDrone [

    | drone mission allocator selected |

    drone := Drone new.

    drone state: #available.

    mission := DroneMission new.
    mission id: #Mission1.
    mission requiredSkills: #().
    mission requiredEnergy: 5.

    allocator := MissionAllocator new.

    selected := allocator
        selectDroneFor: mission
        from: { drone }.

    self assert: selected equals: drone.

]

{ #category : 'tests' }
MissionAllocatorTest >> testSelectDroneWithRequiredSkills [

    | drone mission allocator selected |

    drone := Drone new.
    drone state: #available.
    drone energy: 20.
    drone skills: #(T H).

    mission := DroneMission new.
    mission id: #MissionSkills.
    mission requiredSkills: #(T).
    mission requiredEnergy: 5.

    allocator := MissionAllocator new.

    selected := allocator
        selectDroneFor: mission
        from: { drone }.

    self assert: selected equals: drone.

]
