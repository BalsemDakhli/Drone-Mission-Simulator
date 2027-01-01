Class {
	#name : 'FleetPort',
	#superclass : 'Object',
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'as yet unclassified' }
FleetPort >> completionFor: aTask [

    self subclassResponsibility

]

{ #category : 'as yet unclassified' }
FleetPort >> confirmAssignment: aTask to: anActor [

    self subclassResponsibility

]

{ #category : 'as yet unclassified' }
FleetPort >> offersFor: aTask [

    self subclassResponsibility

]
