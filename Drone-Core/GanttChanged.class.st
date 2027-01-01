Class {
	#name : 'GanttChanged',
	#superclass : 'Announcement',
	#instVars : [
		'source'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'accessing' }
GanttChanged class >> source: anObject [

    ^ self new
        source: anObject;
        yourself

]

{ #category : 'accessing' }
GanttChanged >> source [

    ^ source

]

{ #category : 'accessing' }
GanttChanged >> source: anObject [

    source := anObject

]
