Class {
	#name : 'CentralizedElection',
	#superclass : 'ElectionPolicy',
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'as yet unclassified' }
CentralizedElection >> electIn: aScenario [

    | responses |

    responses := self collectResponsesFrom: aScenario.

    ^ self selectLeaderFrom: responses

]

{ #category : 'as yet unclassified' }
CentralizedElection >> selectLeaderFrom: responses [

    | eligible selected |

    eligible := responses select: [ :response |
        response third
    ].

    eligible isEmpty ifTrue: [
        self error: 'No eligible leader found'
    ].

    selected := eligible first.

    eligible do: [ :response |

        | candidateId selectedId |

        candidateId := response first id asString.
        selectedId := selected first id asString.

        (response second > selected second
            or: [
                response second = selected second
                    and: [ candidateId < selectedId ]
            ])
            ifTrue: [
                selected := response
            ].
    ].

    ^ selected first

]
