Class {
	#name : 'SchedulerTest',
	#superclass : 'TestCase',
	#instVars : [
		'graph',
		'a',
		'b',
		'c',
		'scheduler'
	],
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'running' }
SchedulerTest >> setUp [

    | droneA droneB droneC |

    super setUp.

    graph := Graph new.

    droneA := Drone new.
    droneB := Drone new.
    droneC := Drone new.

    a := GraphNode new.
    b := GraphNode new.
    c := GraphNode new.

    a payload: droneA.
    b payload: droneB.
    c payload: droneC.

    droneA state: 10.
    droneB state: 20.
    droneC state: 30.

    graph addNode: a.
    graph addNode: b.
    graph addNode: c.

    graph connect: a to: b.
    graph connect: b to: c.

    scheduler := Scheduler new.
    scheduler graph: graph

]

{ #category : 'tests' }
SchedulerTest >> testParallelStep [

    scheduler parallelStep.

    self assert: a payload state equals: 15.
    self assert: b payload state equals: 25.
    self assert: c payload state equals: 30.

    self assert: scheduler round equals: 1

]

{ #category : 'tests' }
SchedulerTest >> testSequentialAndParallelProduceSameResults [

    | sequentialStates parallelStates parallelGraph
      parallelA parallelB parallelC
      droneA droneB droneC parallelScheduler |

    "Calcul sequentiel"
    scheduler step.

    sequentialStates := {
        a payload state.
        b payload state.
        c payload state
    }.

    "Creation d'un deuxieme graphe independant"
    parallelGraph := Graph new.

    droneA := Drone new.
    droneB := Drone new.
    droneC := Drone new.

    droneA state: 10.
    droneB state: 20.
    droneC state: 30.

    parallelA := GraphNode new.
    parallelB := GraphNode new.
    parallelC := GraphNode new.

    parallelA payload: droneA.
    parallelB payload: droneB.
    parallelC payload: droneC.

    parallelGraph addNode: parallelA.
    parallelGraph addNode: parallelB.
    parallelGraph addNode: parallelC.

    parallelGraph connect: parallelA to: parallelB.
    parallelGraph connect: parallelB to: parallelC.

    parallelScheduler := Scheduler new.
    parallelScheduler graph: parallelGraph.

    "Calcul parallele"
    parallelScheduler parallelStep.

    parallelStates := {
        droneA state.
        droneB state.
        droneC state
    }.

    self assert: sequentialStates equals: parallelStates.
    self assert: scheduler round equals: parallelScheduler round

]

{ #category : 'tests' }
SchedulerTest >> testSequentialStep [

    scheduler step.

    self assert: a payload state equals: 15.
    self assert: b payload state equals: 25.
    self assert: c payload state equals: 30.

    self assert: scheduler round equals: 1

]
