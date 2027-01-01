Class {
	#name : 'Actor',
	#superclass : 'Object',
	#instVars : [
		'name',
		'role',
		'tasks'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'as yet unclassified' }
Actor class >> name: aName role: aRole [

    ^ self new
        name: aName;
        role: aRole;
        yourself

]

{ #category : 'adding' }
Actor >> addTask: aTask [

    (tasks includes: aTask) ifFalse: [
        tasks add: aTask
    ].

    ^ aTask

]

{ #category : 'initialization' }
Actor >> initialize [

    super initialize.
    name := ''.
    role := ''.
    tasks := OrderedCollection new

]

{ #category : 'accessing' }
Actor >> name [

    ^ name

]

{ #category : 'accessing' }
Actor >> name: aName [

    name := aName

]

{ #category : 'accessing' }
Actor >> role [

    ^ role

]

{ #category : 'accessing' }
Actor >> role: aRole [

    role := aRole

]

{ #category : 'accessing' }
Actor >> tasks [

    ^ tasks

]

{ #category : 'accessing' }
Actor >> tasks: aCollection [

    tasks := aCollection

]
