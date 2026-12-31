Class {
	#name : 'BarrierTest',
	#superclass : 'TestCase',
	#instVars : [
		'barrier'
	],
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'running' }
BarrierTest >> setUp [

    super setUp.

    barrier := Barrier for: 3

]

{ #category : 'tests' }
BarrierTest >> testBarrierCanBeReused [

    | completed |

    completed := Semaphore new.

    3 timesRepeat: [
        [
            barrier arriveAndWait.
            completed signal
        ] fork
    ].

    3 timesRepeat: [
        completed wait
    ].

    3 timesRepeat: [
        [
            barrier arriveAndWait.
            completed signal
        ] fork
    ].

    3 timesRepeat: [
        completed wait
    ].

    self assert: barrier arrived equals: 0.
    self assert: barrier parties equals: 3

]

{ #category : 'tests' }
BarrierTest >> testBarrierInitialization [

    self assert: barrier parties equals: 3.
    self assert: barrier arrived equals: 0

]

{ #category : 'tests' }
BarrierTest >> testBarrierRejectsZeroParticipants [

    self
        should: [ Barrier for: 0 ]
        raise: Error

]

{ #category : 'tests' }
BarrierTest >> testBarrierReleasesAllProcesses [

    | completed |

    completed := Semaphore new.

    3 timesRepeat: [
        [
            barrier arriveAndWait.
            completed signal
        ] fork
    ].

    3 timesRepeat: [
        completed wait
    ].

    self assert: barrier arrived equals: 0

]
