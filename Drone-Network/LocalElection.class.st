Class {
	#name : 'LocalElection',
	#superclass : 'ElectionPolicy',
	#instVars : [
		'trace'
	],
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'as yet unclassified' }
LocalElection >> electFrom: aScenario [

    | start visited leader |

    trace := OrderedCollection new.

    start := aScenario nodeAt: #A.

    visited := Set new.

    visited add: aScenario orchestrator.

    ((aScenario graph activeNeighborsOf:
        aScenario orchestrator) includes: start)
            ifFalse: [ ^ nil ].

    trace add: { #forward. #O. #A }.

    leader := self
        visit: start
        in: aScenario
        visited: visited.

    leader ifNotNil: [

        trace add: {
            #return.
            #A.
            #O.
            leader id
        }
    ].

    ^ leader

]

{ #category : 'accessing' }
LocalElection >> trace [

    ^ trace

]

{ #category : 'visiting' }
LocalElection >> visit: aNode in: aScenario visited: visited [

    | neighbors leader |

    visited add: aNode.

    trace add: { #visit. aNode id }.

    aNode acceptLeadership ifTrue: [

        trace add: { #accepted. aNode id }.

        ^ aNode
    ].

    trace add: { #refused. aNode id }.

    neighbors := (aScenario graph
        activeNeighborsOf: aNode)
            asSortedCollection: [ :x :y |
                x id asString < y id asString
            ].

    neighbors do: [ :neighbor |

        (visited includes: neighbor) ifFalse: [

            trace add: {
                #forward.
                aNode id.
                neighbor id
            }.

            leader := self
                visit: neighbor
                in: aScenario
                visited: visited.

            leader ifNotNil: [

                trace add: {
                    #return.
                    neighbor id.
                    aNode id.
                    leader id
                }.

                ^ leader
            ]
        ]
    ].

    ^ nil

]
