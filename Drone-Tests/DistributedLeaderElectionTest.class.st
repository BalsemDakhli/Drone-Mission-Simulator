Class {
	#name : 'DistributedLeaderElectionTest',
	#superclass : 'TestCase',
	#category : 'Drone-Tests',
	#package : 'Drone-Tests'
}

{ #category : 'tests' }
DistributedLeaderElectionTest >> testAutomaticConvergence [

    | graph a b c election result candidates |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.
    c := GraphNode new.

    a id: 5.
    b id: 3.
    c id: 1.

    graph addNode: a.
    graph addNode: b.
    graph addNode: c.

    graph connect: a to: b.
    graph connect: b to: c.

    election := DistributedLeaderElection new.

    result := election runOn: graph.

    candidates := result at: #candidates.

    self assert: (candidates at: a) equals: 1.
    self assert: (candidates at: b) equals: 1.
    self assert: (candidates at: c) equals: 1.

    self assert: (result at: #rounds) equals: 3

]

{ #category : 'tests' }
DistributedLeaderElectionTest >> testDisconnectedGraph [

    | graph a b c d election leaders groups |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.
    c := GraphNode new.
    d := GraphNode new.

    a id: 5.
    b id: 1.
    c id: 8.
    d id: 2.

    graph addNode: a.
    graph addNode: b.
    graph addNode: c.
    graph addNode: d.

    graph connect: a to: b.
    graph connect: c to: d.

    election := DistributedLeaderElection new.

    leaders := election leaderIdsFrom: graph.

    groups := election groupsByLeaderFrom: graph.

    self assert: leaders size equals: 2.
    self assert: (leaders includes: 1).
    self assert: (leaders includes: 2).

    self assert: (groups at: 1) size equals: 2.
    self assert: (groups at: 2) size equals: 2.

    self assert: ((groups at: 1) includes: a).
    self assert: ((groups at: 2) includes: c).

    self assert: (election numberOfGroupsFrom: graph)
        equals: 2

]

{ #category : 'tests' }
DistributedLeaderElectionTest >> testInitializeCandidates [

    | graph a b election candidates |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.

    a id: 5.
    b id: 2.

    graph addNode: a.
    graph addNode: b.

    election := DistributedLeaderElection new.

    candidates := election initializeCandidatesFrom: graph.

    self assert: candidates size equals: 2.
    self assert: (candidates at: a) equals: 5.
    self assert: (candidates at: b) equals: 2

]

{ #category : 'tests' }
DistributedLeaderElectionTest >> testSingleNode [

    | graph node election result candidates |

    graph := Graph new.

    node := GraphNode new.
    node id: 7.

    graph addNode: node.

    election := DistributedLeaderElection new.

    result := election runOn: graph.

    candidates := result at: #candidates.

    self assert: (candidates at: node) equals: 7.
    self assert: (result at: #rounds) equals: 1.

    self assert: (election numberOfGroupsFrom: graph)
        equals: 1

]

{ #category : 'tests' }
DistributedLeaderElectionTest >> testSinglePropagationStep [

    | graph a b c election candidates nextCandidates |

    graph := Graph new.

    a := GraphNode new.
    b := GraphNode new.
    c := GraphNode new.

    a id: 5.
    b id: 3.
    c id: 1.

    graph addNode: a.
    graph addNode: b.
    graph addNode: c.

    graph connect: a to: b.
    graph connect: b to: c.

    election := DistributedLeaderElection new.

    candidates := election initializeCandidatesFrom: graph.

    nextCandidates := election
        stepFrom: candidates
        inGraph: graph.

    self assert: (nextCandidates at: a) equals: 3.
    self assert: (nextCandidates at: b) equals: 1.
    self assert: (nextCandidates at: c) equals: 1.

    self assert: (candidates at: a) equals: 5.
    self assert: (candidates at: b) equals: 3

]
