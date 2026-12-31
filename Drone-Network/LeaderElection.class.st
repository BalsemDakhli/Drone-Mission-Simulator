Class {
	#name : 'LeaderElection',
	#superclass : 'Object',
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'election' }
LeaderElection >> electAllClustersFrom: aGraph [

    | leaders |

    leaders := Dictionary new.

    aGraph nodes do: [ :node |
        node cluster ifNotNil: [
            leaders
                at: node cluster
                ifAbsentPut: [
                    self
                        electFrom: aGraph
                        inCluster: node cluster
                ]
        ]
    ].

    ^ leaders

]

{ #category : 'as yet unclassified' }
LeaderElection >> electFrom: aGraph [

    | leader |

    aGraph nodes isEmpty ifTrue: [ ^ nil ].

    leader := aGraph nodes first.

    aGraph nodes do: [ :node |
        node id < leader id ifTrue: [
            leader := node
        ]
    ].

    ^ leader

]

{ #category : 'election' }
LeaderElection >> electFrom: aGraph inCluster: aCluster [

    | leader |

    leader := nil.

    aGraph nodes do: [ :node |
        node cluster = aCluster ifTrue: [
            leader
                ifNil: [ leader := node ]
                ifNotNil: [
                    node id < leader id ifTrue: [
                        leader := node
                    ]
                ]
        ]
    ].

    ^ leader

]
