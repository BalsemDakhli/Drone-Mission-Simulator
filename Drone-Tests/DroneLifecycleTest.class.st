Class {
	#name : 'DroneLifecycleTest',
	#superclass : 'TestCase',
	#instVars : [
		'drone'
	],
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'running' }
DroneLifecycleTest >> setUp [

    super setUp.

    drone := Drone new.

    drone energy: 20.
    drone capacity: 20.

]

{ #category : 'tests' }
DroneLifecycleTest >> testAssignMission [

    drone assignMission: #Mission1.

    self assert: drone state equals: #inMission.

    self assert: drone mission equals: #Mission1.

]

{ #category : 'tests' }
DroneLifecycleTest >> testCannotStartChargingWhenAvailable [

    self
        should: [ drone startCharging ]
        raise: Error.

    self assert: drone isAvailable.

]

{ #category : 'tests' }
DroneLifecycleTest >> testCompleteChargingCycle [

    drone assignMission: #Mission1.

    drone consumeEnergy: 5.

    drone completeMission.

    drone startCharging.

    self assert: drone isCharging.

    drone finishCharging.

    self assert: drone isAvailable.

    self assert: drone energy equals: 20.

]

{ #category : 'tests' }
DroneLifecycleTest >> testCompleteMission [

    drone assignMission: #Mission1.

    drone completeMission.

    self assert: drone state equals: #returning.

    self assert: drone mission isNil.

]

{ #category : 'tests' }
DroneLifecycleTest >> testConsumeEnergy [

    drone consumeEnergy: 5.

    self assert: drone energy equals: 15.

]

{ #category : 'tests' }
DroneLifecycleTest >> testInitialState [

    self assert: drone state equals: #available.

    self assert: drone energy equals: 20.

    self assert: drone isAvailable.

]
