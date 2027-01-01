Class {
	#name : 'DroneMission',
	#superclass : 'Object',
	#instVars : [
		'id',
		'requiredSkills',
		'requiredEnergy'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'accessing' }
DroneMission >> id [

    ^ id

]

{ #category : 'accessing' }
DroneMission >> id: anId [

    id := anId

]

{ #category : 'testing' }
DroneMission >> isValid [

    ^ id notNil
        and: [ requiredSkills notNil
        and: [ requiredEnergy notNil
        and: [ requiredEnergy > 0 ] ] ]

]

{ #category : 'accessing' }
DroneMission >> requiredEnergy [

    ^ requiredEnergy

]

{ #category : 'accessing' }
DroneMission >> requiredEnergy: aNumber [

    aNumber <= 0 ifTrue: [
        self error: 'Required energy must be positive'
    ].

    requiredEnergy := aNumber

]

{ #category : 'accessing' }
DroneMission >> requiredSkills [

    ^ requiredSkills

]

{ #category : 'accessing' }
DroneMission >> requiredSkills: aCollection [

    requiredSkills := aCollection asSet

]
