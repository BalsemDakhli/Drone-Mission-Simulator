Class {
	#name : 'SimplifiedElection',
	#superclass : 'ElectionPolicy',
	#category : 'Drone-Network',
	#package : 'Drone-Network'
}

{ #category : 'as yet unclassified' }
SimplifiedElection >> electIn: aScenario [

    | leader |

    leader := aScenario electedLeader.

    leader ifNil: [
        self error: 'No configured leader'
    ].

    ^ leader

]
