Class {
	#name : 'GanttTest',
	#superclass : 'TestCase',
	#instVars : [
		'gantt',
		't',
		'h',
		'p',
		'v',
		's',
		'actorA',
		'actorB',
		'actorC'
	],
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'running' }
GanttTest >> setUp [

    super setUp.

    gantt := Gantt named: 'Drone Mission Planning'.

    t := MyTask name: 'Temperature' start: 0 end: 2.
    h := MyTask name: 'Humidity' start: 0 end: 4.
    p := MyTask name: 'Pressure' start: 0 end: 2.
    v := MyTask name: 'Validation' start: 2 end: 4.
    s := MyTask name: 'Synthesis' start: 4 end: 5.

    gantt addTask: t.
    gantt addTask: h.
    gantt addTask: p.
    gantt addTask: v.
    gantt addTask: s.

    t addSuccessor: v.
    p addSuccessor: v.
    h addSuccessor: s.
    v addSuccessor: s.

    actorA := Actor name: 'Drone A' role: 'worker'.
    actorB := Actor name: 'Drone B' role: 'worker'.
    actorC := Actor name: 'Drone C' role: 'worker'.

    gantt addActor: actorA.
    gantt addActor: actorB.
    gantt addActor: actorC.

    actorA addTask: t.
    actorA addTask: v.
    actorB addTask: h.
    actorC addTask: p.
    actorC addTask: s.

]

{ #category : 'tests' }
GanttTest >> testGanttContainsFiveTasks [

    self assert: gantt tasks size equals: 5.

]

{ #category : 'tests' }
GanttTest >> testGanttContainsFourDependencies [

    self assert: gantt allPrecedences size equals: 4.

]

{ #category : 'tests' }
GanttTest >> testGanttContainsThreeActors [

    self assert: gantt actors size equals: 3.

]

{ #category : 'tests' }
GanttTest >> testSynthesisEndsAtRoundFive [

    self assert: s endDate equals: 5.

    self assert: s predecessors size equals: 2.

]

{ #category : 'tests' }
GanttTest >> testValidationHasTwoPredecessors [

    self assert: v predecessors size equals: 2.

    self assert: (v predecessors includes: t).
    self assert: (v predecessors includes: p).

]
