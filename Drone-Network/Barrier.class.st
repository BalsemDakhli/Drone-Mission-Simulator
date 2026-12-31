Class {
	#name : 'Barrier',
	#superclass : 'Object',
	#instVars : [
		'parties',
		'arrived',
		'mutex',
		'gate'
	],
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'instance creation' }
Barrier class >> for: anInteger [

    ^ self new initializeFor: anInteger
]

{ #category : 'as yet unclassified' }
Barrier >> arriveAndWait [

    | currentGate |

    mutex critical: [
        currentGate := gate.

        arrived := arrived + 1.

        arrived = parties ifTrue: [
            arrived := 0.

            gate := Semaphore new.

            parties timesRepeat: [
                currentGate signal
            ].
        ].
    ].

    currentGate wait.

    ^ self

]

{ #category : 'initialization' }
Barrier >> arrived [
    ^ arrived
]

{ #category : 'initialization' }
Barrier >> initializeFor: anInteger [

    super initialize.

    anInteger > 0 ifFalse: [
        self error: 'Number of participants must be positive'
    ].

    parties := anInteger.
    arrived := 0.
    mutex := Semaphore forMutualExclusion.
    gate := Semaphore new.

    ^ self

]

{ #category : 'initialization' }
Barrier >> parties [
    ^ parties
]
