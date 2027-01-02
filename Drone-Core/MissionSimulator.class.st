Class {
	#name : 'MissionSimulator',
	#superclass : 'Object',
	#instVars : [
		'currentTime',
		'stepNumber',
		'pendingEvents',
		'trace',
		'graph',
		'gantt',
		'completedTasks'
	],
	#category : 'Drone-Core',
	#package : 'Drone-Core'
}

{ #category : 'as yet unclassified' }
MissionSimulator >> actorForTask: aTask in: actorsByTask [

    ^ actorsByTask
        at: aTask
        ifAbsent: [
            self error: 'No actor registered for task'
        ]

]

{ #category : 'accessing' }
MissionSimulator >> completedTasks [

    ^ completedTasks
]

{ #category : 'as yet unclassified' }
MissionSimulator >> contributorCountFor: assignments [

    | contributors |

    contributors := IdentitySet new.

    assignments do: [ :entry |
        contributors add: entry second
    ].

    ^ contributors size

]

{ #category : 'accessing' }
MissionSimulator >> currentTime [
    ^ currentTime
]

{ #category : 'accessing' }
MissionSimulator >> gantt [
    ^ gantt
]

{ #category : 'accessing' }
MissionSimulator >> graph [
    ^ graph
]

{ #category : 'initialization' }
MissionSimulator >> initialize [

    super initialize.

    currentTime := 0.
    stepNumber := 0.
    pendingEvents := OrderedCollection new.
    trace := OrderedCollection new.
    completedTasks := OrderedCollection new.
]

{ #category : 'initialization' }
MissionSimulator >> initializeWithGraph: aGraph gantt: aGantt [

    self initialize.

    graph := aGraph.
    gantt := aGantt.

    ^ self

]

{ #category : 'as yet unclassified' }
MissionSimulator >> makespan [

    ^ currentTime
]

{ #category : 'as yet unclassified' }
MissionSimulator >> makespanFor: assignments [

    | completionTimes |

    completionTimes := Dictionary new.

    assignments do: [ :entry |

        | task drone start finish |

        task := entry first.

        start := task predecessors
            inject: 0
            into: [ :latest :pred |
                latest max: (completionTimes at: pred ifAbsent: [ 0 ])
            ].

        finish := start + task duration.

        completionTimes at: task put: finish.
    ].

    ^ completionTimes values
        inject: 0
        into: [ :maximum :value |
            maximum max: value
        ]

]

{ #category : 'as yet unclassified' }
MissionSimulator >> memento [

    | snapshot |

    snapshot := MissionMemento new.

    snapshot currentTime: currentTime.
    snapshot stepNumber: stepNumber.
    snapshot pendingEvents: pendingEvents copy.
    snapshot trace: trace copy.
    snapshot completedTasks: completedTasks copy.

    ^ snapshot

]

{ #category : 'as yet unclassified' }
MissionSimulator >> nextEvent [

    pendingEvents isEmpty ifTrue: [
        ^ nil
    ].

    pendingEvents sort: [ :a :b |
        a date < b date
    ].

    ^ pendingEvents removeFirst

]

{ #category : 'accessing' }
MissionSimulator >> pendingEvents [
    ^ pendingEvents

]

{ #category : 'as yet unclassified' }
MissionSimulator >> readyTasksFrom: tasks [

    ^ tasks select: [ :task |

        (completedTasks anySatisfy: [ :done |
            done == task
        ]) not
        and: [
            task predecessors allSatisfy: [ :pred |
                completedTasks anySatisfy: [ :done |
                    done == pred
                ]
            ]
        ]
    ]

]

{ #category : 'as yet unclassified' }
MissionSimulator >> restore: aMemento [

    currentTime := aMemento currentTime.
    stepNumber := aMemento stepNumber.
    pendingEvents := aMemento pendingEvents copy.
    trace := aMemento trace copy.
    completedTasks := aMemento completedTasks copy.

    ^ self

]

{ #category : 'as yet unclassified' }
MissionSimulator >> restoreIndependently: aMemento [

    self restore: aMemento.

    ^ self

]

{ #category : 'running' }
MissionSimulator >> run [

    | result |

    [
        pendingEvents isEmpty
    ] whileFalse: [
        result := self step.
    ].

    ^ trace

]

{ #category : 'as yet unclassified' }
MissionSimulator >> runMission: tasks actorsByTask: actors adapter: anAdapter [

    | scheduled |

    completedTasks := OrderedCollection new.

    scheduled := self
        scheduleReadyTasks: tasks
        actorsByTask: actors
        adapter: anAdapter.

    scheduled isEmpty ifTrue: [
        self error: 'No initial task is ready'
    ].

    [ completedTasks size < tasks size ] whileTrue: [

        pendingEvents isEmpty ifTrue: [
            self error: 'Mission blocked: no pending events'
        ].

        self step.

        self
            scheduleNewlyReadyTasks: tasks
            actorsByTask: actors
            adapter: anAdapter.
    ].

    ^ trace

]

{ #category : 'stepping' }
MissionSimulator >> runUntilEmpty [

    | result |

    [ pendingEvents isEmpty ] whileFalse: [
        result := self step.

        result == #noPendingEvent ifTrue: [
            ^ result
        ].
    ].

    ^ trace

]

{ #category : 'schedulling' }
MissionSimulator >> schedule: anEvent [

    pendingEvents add: anEvent.
    ^ anEvent

]

{ #category : 'as yet unclassified' }
MissionSimulator >> scheduleAssignmentOf: aTask to: anActor at: aDate using: anAdapter [

    | event |

    event := MissionEvent new.

    event date: aDate.
    event source: #gantt.
    event destination: #fleet.
    event payload: aTask.

    event activation: [ :task |

        task startDate: aDate.

        task isReady ifFalse: [
            self error: 'Task is not ready'
        ].

        anAdapter
            confirmAssignment: task
            to: anActor
    ].

    self schedule: event.

    ^ event

]

{ #category : 'as yet unclassified' }
MissionSimulator >> scheduleCompletionOf: aTask actor: anActor at: aDate using: anAdapter [

    | event |

    event := MissionEvent new.
    event date: aDate.
    event source: aTask.
    event destination: #fleet.
    event payload: aTask.

    event activation: [ :task |
        anAdapter completionFor: anActor at: aDate.

        (completedTasks anySatisfy: [ :done |
            done == task
        ]) ifFalse: [
            completedTasks add: task
        ].

        task
    ].

    self schedule: event.

    ^ event
]

{ #category : 'as yet unclassified' }
MissionSimulator >> scheduleCompletionOf: aTask at: aDate [

    | event |

    event := MissionEvent new.

    event date: aDate.
    event source: aTask.
    event destination: #gantt.
    event payload: aTask.

    event activation: [ :task |
        task actualEnd: aDate.
        completedTasks add: task.
        task
    ].

    self schedule: event.

    ^ event

]

{ #category : 'as yet unclassified' }
MissionSimulator >> scheduleCompletionOf: aTask at: aDate using: anAdapter [

    | event |

    event := MissionEvent new.

    event date: aDate.
    event source: aTask.
    event destination: #fleet.
    event payload: aTask.

    event activation: [ :task |

        anAdapter completionFor: task at: aDate.

        (completedTasks anySatisfy: [ :done |
            done == task
        ]) ifFalse: [
            completedTasks add: task
        ].

        task
    ].

    self schedule: event.

    ^ event

]

{ #category : 'as yet unclassified' }
MissionSimulator >> scheduleNewlyReadyTasks: tasks actorsByTask: actors adapter: anAdapter [

    | ready scheduled |

    ready := self readyTasksFrom: tasks.
    scheduled := OrderedCollection new.

    ready do: [ :task |

        | alreadyScheduled |

        alreadyScheduled :=
            pendingEvents anySatisfy: [ :event |
                event payload == task
            ].

        alreadyScheduled ifFalse: [

            self
                scheduleTask: task
                to: (actors at: task)
                startAt: currentTime
                using: anAdapter.

            scheduled add: task.
        ].
    ].

    ^ scheduled

]

{ #category : 'as yet unclassified' }
MissionSimulator >> scheduleReadyTasks: tasks actorsByTask: actors adapter: anAdapter [

    | ready scheduled |

    ready := self readyTasksFrom: tasks.
    scheduled := OrderedCollection new.

    ready do: [ :task |
        | actor |

        actor := actors at: task.

        self
            scheduleTask: task
            to: actor
            startAt: currentTime
            using: anAdapter.

        scheduled add: task.
    ].

    ^ scheduled

]

{ #category : 'accessing' }
MissionSimulator >> scheduleTask: aTask to: anActor startAt: aDate using: anAdapter [

    | event taskDuration newEndDate |

    taskDuration := aTask duration.

    taskDuration <= 0 ifTrue: [
        self error: 'Invalid task duration'
    ].

    newEndDate := aDate + taskDuration.

    event := MissionEvent new.
    event date: aDate.
    event source: #gantt.
    event destination: #fleet.
    event payload: aTask.

    event activation: [ :task |

        "Update end date before start date"
        task endDate: newEndDate.
        task startDate: aDate.

        task isReady ifFalse: [
            self error: 'Task is not ready'
        ].

        anAdapter
            confirmAssignment: task
            to: anActor.

        self
            scheduleCompletionOf: task
            actor: anActor
            at: newEndDate
            using: anAdapter.

        task
    ].

    self schedule: event.

    ^ event

]

{ #category : 'stepping' }
MissionSimulator >> step [

    | event result entry |

    event := self nextEvent.

    event ifNil: [
        ^ #noPendingEvent
    ].

    currentTime := currentTime max: event date.
    stepNumber := stepNumber + 1.

    result := event execute.

    entry := Dictionary new.
    entry at: #step put: stepNumber.
    entry at: #date put: currentTime.
    entry at: #source put: event source.
    entry at: #destination put: event destination.
    entry at: #result put: result.

    trace add: entry.

    ^ result

]

{ #category : 'accessing' }
MissionSimulator >> stepNumber [
    ^ stepNumber
]

{ #category : 'accessing' }
MissionSimulator >> trace [
    ^ trace
]
