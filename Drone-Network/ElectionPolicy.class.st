Class {
	#name : 'ElectionPolicy',
	#superclass : 'Object',
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'as yet unclassified' }
ElectionPolicy >> collectResponsesFrom: aScenario [

    | reachable responses |

    reachable := aScenario graph
        reachableNodesFrom: aScenario orchestrator.

    responses := OrderedCollection new.

    reachable do: [ :node |

        node ~~ aScenario orchestrator ifTrue: [

            | drone |

            drone := node payload.

            responses add: {
                node.
                drone energy.
                drone isEligible
            }
        ]
    ].

    ^ responses

]

{ #category : 'as yet unclassified' }
ElectionPolicy >> electFrom: aScenario [

    | responses best |

    responses := self collectResponsesFrom: aScenario.

    best := nil.

    responses do: [ :response |

        response third ifTrue: [

            best
                ifNil: [ best := response ]
                ifNotNil: [

                    ((response second > best second)
                        or: [
                            response second = best second
                            and: [
                                response first id asString
                                    < best first id asString
                            ]
                        ]) ifTrue: [
                            best := response
                        ]
                ]
        ]
    ].

    ^ best
        ifNil: [ nil ]
        ifNotNil: [ best first ]

]
