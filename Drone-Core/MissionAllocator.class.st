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
