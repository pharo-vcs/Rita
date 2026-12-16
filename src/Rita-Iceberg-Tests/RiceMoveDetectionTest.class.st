"
I check that the diff of a git commit pairs what it moved and renamed, through `RiMoveDetector`. `RiMoveDetectorTest` checks the pairing rules themselves, on trees built by hand.

My history has two commits on top of the skeleton of `RiceDiffQueryFixture`, whose private methods write and commit the Tonel files: the first adds class A in RiMockPackage1 and class B in RiMockPackage2, the second moves A to RiMockPackage2 and renames the method `one` of B to `uno`.

Instance variables:
- fixture: the `RiceDiffQueryFixture` that writes and commits the files, without its own scripted history.
- commit: the second commit, the one that moves and renames.
"
Class {
	#name : 'RiceMoveDetectionTest',
	#superclass : 'RiceTestCase',
	#instVars : [
		'fixture',
		'commit'
	],
	#category : 'Rita-Iceberg-Tests-Diff',
	#package : 'Rita-Iceberg-Tests',
	#tag : 'Diff'
}

{ #category : 'helpers' }
RiceMoveDetectionTest >> operationsNamed: aString [

	| operations |
	operations := OrderedCollection new.
	(fixture riRepository commitAtSha: commit id) diffToParent tree allChildrenDo: [ :node | node definition name = aString ifTrue: [ operations add: node value ] ].
	^ operations
]

{ #category : 'running' }
RiceMoveDetectionTest >> setUp [

	super setUp.
	fixture := RiceDiffQueryFixture new
		           repository: self repository;
		           yourself.
	fixture writeSkeleton.
	fixture
		writeClassNamed: 'A'
		inPackage: fixture packageName1
		instanceVariables: #(  )
		methods: { ('two' -> '^2') }.
	fixture
		writeClassNamed: 'B'
		inPackage: fixture packageName2
		instanceVariables: #(  )
		methods: { ('one' -> '^ self two + 1') }.
	fixture commitWithMessage: 'Add A and B'.

	fixture removeFileAt: fixture packageName1 , '/A.class.st'.
	fixture
		writeClassNamed: 'A'
		inPackage: fixture packageName2
		instanceVariables: #(  )
		methods: { ('two' -> '^2') }.
	fixture
		writeClassNamed: 'B'
		inPackage: fixture packageName2
		instanceVariables: #(  )
		methods: { ('uno' -> '^ self two + 1') }.
	commit := fixture commitWithMessage: 'Move A and rename B>>one'
]

{ #category : 'tests' }
RiceMoveDetectionTest >> testClassMovedToAnotherPackage [

	| operations move |
	operations := self operationsNamed: 'A'.
	self assert: operations size equals: 2.
	move := operations detect: [ :operation | operation isMove ].
	self deny: move isRename.
	self assert: move originContainerName equals: fixture packageName1.
	self assert: move origin isMoveOrigin.
	self assert: (operations includes: move origin)
]

{ #category : 'tests' }
RiceMoveDetectionTest >> testMethodRenamed [

	| renames |
	renames := self operationsNamed: #uno.
	self assert: renames size equals: 1.
	self assert: renames first isRename.
	self assert: renames first oldDefinition selector equals: #one.
	self assertEmpty: (self operationsNamed: #one)
]
