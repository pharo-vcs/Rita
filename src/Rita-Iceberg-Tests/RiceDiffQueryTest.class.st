Class {
	#name : 'RiceDiffQueryTest',
	#superclass : 'RiceTestCase',
	#instVars : [
		'fixture'
	],
	#category : 'Rita-Iceberg-Tests-Diff',
	#package : 'Rita-Iceberg-Tests',
	#tag : 'Diff'
}

{ #category : 'helpers' }
RiceDiffQueryTest >> queryShowingAllFor: aRiCommit [
	"Answer a query on the changes of aRiCommit, next to everything it did not change."

	^ RiDiffQuery new
		  diff: (aRiCommit diffTo: aRiCommit ancestors first showing: RiRepositoryScope new);
		  yourself
]

{ #category : 'running' }
RiceDiffQueryTest >> setUp [

	super setUp.
	fixture := RiceDiffQueryFixture on: self repository
]

{ #category : 'tests' }
RiceDiffQueryTest >> test01ConsiderOnlyChangedButThereIsntAny [

	| query nodes |
	query := RiDiffQuery new
		diff: fixture riCommit1 diffToParent;
		yourself.
	nodes := query nodesForBehaviors.
	self assert: nodes size equals: 1.
	nodes
		do: [ :each | 
			self assert: each value definition isClassDefinition.
			self assert: each value definition name equals: #A ]
]

{ #category : 'tests' }
RiceDiffQueryTest >> test02ConsiderOnlyChangedThenItSkipsUnmodified [
	| query nodes |
	query := RiDiffQuery new
		diff: fixture riCommit2 diffToParent;
		yourself.
	nodes := query nodesForBehaviors.
	self assert: nodes size equals: 1.
	nodes
		do: [ :each | 
			self assert: each value definition isClassDefinition.
			self assert: each value definition name equals: #B ]
]

{ #category : 'tests' }
RiceDiffQueryTest >> test03ConsiderUnchangedWorks [

	| nodes |
	nodes := (self queryShowingAllFor: fixture riCommit2) nodesForBehaviors.
	self assert: nodes size equals: 2.
	self deny: (nodes detect: [ :node | node value definition name = #A ]) value hasChanges.
	self assert: (nodes detect: [ :node | node value definition name = #B ]) value hasChanges
]

{ #category : 'tests' }
RiceDiffQueryTest >> test04ConsiderUnchangedWithFileChanged [

	self assert: (self queryShowingAllFor: fixture riCommit5) nodesForBehaviors size equals: 1
]

{ #category : 'tests' }
RiceDiffQueryTest >> test05ConsiderUnchangedWithAnotherPackage [

	self assert: (self queryShowingAllFor: fixture riCommit6) nodesForBehaviors size equals: 2
]

{ #category : 'tests' }
RiceDiffQueryTest >> test06ConsiderOnlyChangedWithFiles [

	| query |
	query := RiDiffQuery new
		         diff: fixture riCommit7 diffToParent;
		         yourself.
	self assert: query nodesForFiles size equals: 3
]
