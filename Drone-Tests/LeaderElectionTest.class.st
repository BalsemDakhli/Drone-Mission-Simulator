Class {
	#name : 'LeaderElectionTest',
	#superclass : 'TestCase',
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'tests' }
LeaderElectionTest >> testElectAllClusters [

    | graph a b c d election leaders |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.
    c := GraphNode new.
    d := GraphNode new.

    a id: 5.
    b id: 1.
    c id: 8.
    d id: 2.

    a cluster: 1.
    b cluster: 1.
    c cluster: 2.
    d cluster: 2.

    graph addNode: a.
    graph addNode: b.
    graph addNode: c.
    graph addNode: d.

    election := LeaderElection new.

    leaders := election electAllClustersFrom: graph.

    self assert: leaders size equals: 2.
    self assert: (leaders at: 1) equals: b.
    self assert: (leaders at: 2) equals: d

]

{ #category : 'tests' }
LeaderElectionTest >> testElectAllClustersFromEmptyGraph [

    | graph election leaders |

    graph := Graph new.
    election := LeaderElection new.

    leaders := election electAllClustersFrom: graph.

    self assert: leaders isEmpty

]

{ #category : 'tests' }
LeaderElectionTest >> testElectSmallestId [

    | graph a b c election leader |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.
    c := GraphNode new.

    a id: 3.
    b id: 1.
    c id: 2.

    graph addNode: a.
    graph addNode: b.
    graph addNode: c.

    election := LeaderElection new.
    leader := election electFrom: graph.

    self assert: leader equals: b.
    self assert: leader id equals: 1

]

{ #category : 'tests' }
LeaderElectionTest >> testElectionInClusters [

    | graph a b c d election |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.
    c := GraphNode new.
    d := GraphNode new.

    a id: 5.
    b id: 1.
    c id: 8.
    d id: 2.

    a cluster: 1.
    b cluster: 1.
    c cluster: 2.
    d cluster: 2.

    graph addNode: a.
    graph addNode: b.
    graph addNode: c.
    graph addNode: d.

    election := LeaderElection new.

    self assert: (election electFrom: graph inCluster: 1)
        equals: b.

    self assert: (election electFrom: graph inCluster: 2)
        equals: d

]

{ #category : 'tests' }
LeaderElectionTest >> testEmptyGraph [

    | graph election |

    graph := Graph new.
    election := LeaderElection new.

    self assert: (election electFrom: graph) isNil

]

{ #category : 'tests' }
LeaderElectionTest >> testIgnoreNodesWithoutCluster [

    | graph a b election leaders |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.

    a id: 5.
    a cluster: 1.

    b id: 1.
    b cluster: nil.

    graph addNode: a.
    graph addNode: b.

    election := LeaderElection new.

    leaders := election electAllClustersFrom: graph.

    self assert: leaders size equals: 1.
    self assert: (leaders at: 1) equals: a.
    self deny: (leaders includesKey: nil)

]

{ #category : 'tests' }
LeaderElectionTest >> testLeaderChangesAfterNewNode [

    | graph a b c election |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.

    a id: 5.
    b id: 8.

    graph addNode: a.
    graph addNode: b.

    election := LeaderElection new.

    self assert: (election electFrom: graph)
        equals: a.

    c := GraphNode new.
    c id: 2.

    graph addNode: c.

    self assert: (election electFrom: graph)
        equals: c

]

{ #category : 'tests' }
LeaderElectionTest >> testNonexistentCluster [

    | graph node election |

    graph := Graph new.

    node := GraphNode new.
    node id: 1.
    node cluster: 1.

    graph addNode: node.

    election := LeaderElection new.

    self assert:
        (election electFrom: graph inCluster: 99) isNil

]

{ #category : 'tests' }
LeaderElectionTest >> testSingleNode [

    | graph node election |

    graph := Graph new.

    node := GraphNode new.
    node id: 5.

    graph addNode: node.

    election := LeaderElection new.

    self assert: (election electFrom: graph)
        equals: node

]
