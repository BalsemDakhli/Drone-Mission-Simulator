Class {
	#name : 'DistributedLeaderElection',
	#superclass : 'Object',
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'election' }
DistributedLeaderElection >> groupsByLeaderFrom: aGraph [

    | result candidates groups |

    result := self runOn: aGraph.

    candidates := result at: #candidates.

    groups := Dictionary new.

    candidates keysAndValuesDo: [ :node :leaderId |

        (groups
            at: leaderId
            ifAbsentPut: [ OrderedCollection new ])
                add: node
    ].

    ^ groups

]

{ #category : 'election' }
DistributedLeaderElection >> hasConvergedFrom: previousCandidates to: nextCandidates [

    ^ previousCandidates = nextCandidates

]

{ #category : 'initialization' }
DistributedLeaderElection >> initializeCandidatesFrom: aGraph [

    | candidates |

    candidates := Dictionary new.

    aGraph nodes do: [ :node |
        candidates at: node put: node id
    ].

    ^ candidates

]

{ #category : 'election' }
DistributedLeaderElection >> leaderIdsFrom: aGraph [

    | result candidates |

    result := self runOn: aGraph.

    candidates := result at: #candidates.

    ^ candidates values asSet

]

{ #category : 'as yet unclassified' }
DistributedLeaderElection >> neighborsOf: aNode [

    | neighbors |

    neighbors := Set new.

    neighbors addAll: aNode incoming.
    neighbors addAll: aNode outgoing.

    ^ neighbors

]

{ #category : 'election' }
DistributedLeaderElection >> numberOfGroupsFrom: aGraph [

    ^ (self groupsByLeaderFrom: aGraph) size

]

{ #category : 'election' }
DistributedLeaderElection >> runOn: aGraph [

    | candidates nextCandidates rounds result |

    candidates := self initializeCandidatesFrom: aGraph.
    rounds := 0.

    aGraph nodes isEmpty ifFalse: [

        [
            nextCandidates := self
                stepFrom: candidates
                inGraph: aGraph.

            rounds := rounds + 1.

            self
                hasConvergedFrom: candidates
                to: nextCandidates

        ] whileFalse: [
            candidates := nextCandidates
        ].

        candidates := nextCandidates
    ].

    result := Dictionary new.

    result at: #candidates put: candidates.
    result at: #rounds put: rounds.

    ^ result

]

{ #category : 'as yet unclassified' }
DistributedLeaderElection >> stepFrom: candidates inGraph: aGraph [

    | nextCandidates |

    nextCandidates := Dictionary new.

    aGraph nodes do: [ :node |

        | minimum |

        minimum := candidates at: node.

        (self neighborsOf: node) do: [ :neighbor |

            minimum := minimum min:
                (candidates at: neighbor)
        ].

        nextCandidates at: node put: minimum
    ].

    ^ nextCandidates

]
