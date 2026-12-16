Class {
	#name : 'RiElementRowBuilderTest',
	#superclass : 'TestCase',
	#instVars : [
		'builder'
	],
	#category : 'Rita-UI-Tests-Spec2-Repository',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Repository'
}

{ #category : 'private' }
RiElementRowBuilderTest >> hasGraphAt: aRiElement [
	"The builder answers an empty morph while it has no graph for an element."

	^ (builder hiedraMorphAt: aRiElement) class ~= Morph
]

{ #category : 'private' }
RiElementRowBuilderTest >> historyOfSize: anInteger [
	"Answer a linear history of commits, newest first."

	| commits |
	commits := (1 to: anInteger) collect: [ :index | RiCommitStub new initializeWithRepository: nil ].
	commits overlappingPairsDo: [ :commit :ancestor | commit addAncestor: ancestor ].
	^ commits
]

{ #category : 'running' }
RiElementRowBuilderTest >> performTest [
	"SUnit terminates the processes a test starts. Run the futures out of the shared pool of TaskIt, whose workers would be terminated and leave the next futures waiting."

	TKTConfiguration runner: TKTNewProcessTaskRunner new during: [ super performTest ]
]

{ #category : 'running' }
RiElementRowBuilderTest >> setUp [

	super setUp.
	builder := RiElementRowBuilder newForRepositoryPresenter: (RiRepositoryCommitsPresenter newApplication: SpApplication new)
]

{ #category : 'tests' }
RiElementRowBuilderTest >> testHiedraMorphAtWhileTheGraphIsBuiltInTheBackground [
	"The table can draw its rows at any time, so it must never see a graph whose colors are not computed yet."

	| commits |
	commits := self historyOfSize: 20000.
	builder refreshForElements: commits.
	self deny: (self hasGraphAt: commits first).
	self waitForGraphAt: commits first
]

{ #category : 'tests' }
RiElementRowBuilderTest >> testRefreshForElementsKeepsTheGraphOfTheLastElements [
	"The graph of many commits can be ready after the one of a few commits asked later, and must not replace it."

	| commits lastCommits |
	commits := self historyOfSize: 20.
	lastCommits := commits first: 10.
	builder refreshForElements: lastCommits.
	self waitForGraphAt: lastCommits first.
	builder showHiedraController: (builder newHiedraControllerFor: commits) forElements: commits.
	self assert: (self hasGraphAt: lastCommits last).
	self deny: (self hasGraphAt: commits last)
]

{ #category : 'private' }
RiElementRowBuilderTest >> waitForGraphAt: aRiElement [

	10000 timesRepeat: [
		(self hasGraphAt: aRiElement) ifTrue: [ ^ self ].
		(Delay forMilliseconds: 1) wait ].
	self fail: 'Timeout waiting for the graph'
]
