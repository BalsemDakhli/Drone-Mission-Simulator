Class {
	#name : 'PlanningBridge',
	#superclass : 'Object',
	#instVars : [
		'gantt',
		'fleetPort'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'as yet unclassified' }
PlanningBridge class >> gantt: aGantt fleetPort: aFleetPort [

    ^ self new
        gantt: aGantt;
        fleetPort: aFleetPort;
        yourself

]

{ #category : 'as yet unclassified' }
PlanningBridge >> completionFor: aTask [

    ^ fleetPort completionFor: aTask

]

{ #category : 'as yet unclassified' }
PlanningBridge >> completionFor: aTask at: aDate [

    (gantt tasks includes: aTask) ifFalse: [
        self error: 'Unknown planning task'
    ].

    ^ fleetPort
        completionFor: aTask
        at: aDate

]

{ #category : 'as yet unclassified' }
PlanningBridge >> confirmAssignment: aTask to: anActor [

    (gantt tasks includes: aTask) ifFalse: [
        self error: 'Unknown planning task'
    ].

    (gantt actors includes: anActor) ifFalse: [
        self error: 'Unknown planning actor'
    ].

    ^ fleetPort
        confirmAssignment: aTask
        to: anActor

]

{ #category : 'accessing' }
PlanningBridge >> fleetPort [

    ^ fleetPort

]

{ #category : 'accessing' }
PlanningBridge >> fleetPort: aFleetPort [

    fleetPort := aFleetPort

]

{ #category : 'accessing' }
PlanningBridge >> gantt [

    ^ gantt

]

{ #category : 'accessing' }
PlanningBridge >> gantt: aGantt [

    gantt := aGantt

]

{ #category : 'as yet unclassified' }
PlanningBridge >> offersFor: aTask [

    (gantt tasks includes: aTask) ifFalse: [
        self error: 'Unknown planning task'
    ].

    ^ fleetPort offersFor: aTask

]
