"
I check how `RiRepositoryCommitsPresenter>>#searchCommits:` runs a search in the background: the search button is disabled until the answer, the results are kept in the model, and the button is enabled again after a failure.

The presenter is not built and searches a `RiMatchingRepositoryStub`. The answer comes from a future, so the tests wait for it with a timeout.

## Variables

### Instance variables

- **presenter** (`RiRepositoryCommitsPresenter`): the presenter under test.
- **repository** (`RiMatchingRepositoryStub`): the repository searched by the presenter.
"
Class {
	#name : 'RiRepositoryCommitsPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter',
		'repository'
	],
	#category : 'Rita-UI-Tests-Spec2-Repository',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Repository'
}

{ #category : 'private' }
RiRepositoryCommitsPresenterTest >> searchButton [

	^ presenter instVarNamed: 'searchButton'
]

{ #category : 'running' }
RiRepositoryCommitsPresenterTest >> setUp [

	super setUp.
	repository := RiMatchingRepositoryStub new.
	presenter := RiRepositoryCommitsPresenter newApplication: SpApplication new.
	presenter model: (Dictionary new
		 at: #repository put: repository;
		 yourself)
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testSearchCommitsDisablesTheSearchButtonUntilTheResultsAreShown [

	| search |
	search := RiCommitSearch new.
	search commitId: 'abc'.
	repository results: #(  ).
	presenter searchCommits: search.
	self deny: self searchButton isEnabled.
	self waitUntil: [ self searchButton isEnabled ]
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testSearchCommitsEnablesTheSearchButtonAfterAFailure [

	| search |
	search := RiCommitSearch new.
	search commitId: 'abc'.
	repository failWith: Error new.
	presenter searchCommits: search.
	self waitUntil: [ self searchButton isEnabled ]
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testSearchCommitsShowsTheResultsInTheModel [

	| search |
	search := RiCommitSearch new.
	search commitId: 'abc'.
	repository results: #(  ).
	presenter searchCommits: search.
	self waitUntil: [ presenter model includesKey: #elementsInSearchResult ].
	self assert: (presenter model at: #elementsInSearchResult) equals: #(  )
]

{ #category : 'private' }
RiRepositoryCommitsPresenterTest >> waitUntil: aBlock [

	50 timesRepeat: [
		aBlock value ifTrue: [ ^ self ].
		(Delay forMilliseconds: 100) wait ].
	self fail: 'Timeout waiting for the search results'
]
