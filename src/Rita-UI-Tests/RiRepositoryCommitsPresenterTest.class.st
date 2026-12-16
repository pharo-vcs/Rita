"
I check how `RiRepositoryCommitsPresenter>>#searchCommits:` runs a search in the background: the search button is disabled until the answer, the results are kept, and the button is enabled again after a failure. I also check the pins it keeps.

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

{ #category : 'helpers' }
RiRepositoryCommitsPresenterTest >> menuItemNamesFor: aRiElement [

	| table |
	table := presenter instVarNamed: 'table'.
	table
		items: { aRiElement };
		selectItem: aRiElement.
	^ presenter contextMenuForTable menuGroups flatCollect: [ :group | group menuItems collect: [ :item | item name ] ]
]

{ #category : 'helpers' }
RiRepositoryCommitsPresenterTest >> newCommitWithId: aString [

	^ RiCommitStub basicNew
		  initializeWithRepository: repository;
		  id: aString;
		  yourself
]

{ #category : 'running' }
RiRepositoryCommitsPresenterTest >> performTest [
	"SUnit terminates the processes a test starts. Run the futures out of the shared pool of TaskIt, whose workers would be terminated and leave the next futures waiting."

	TKTConfiguration runner: TKTNewProcessTaskRunner new during: [ super performTest ]
]

{ #category : 'private' }
RiRepositoryCommitsPresenterTest >> searchButton [

	^ presenter instVarNamed: 'searchButton'
]

{ #category : 'running' }
RiRepositoryCommitsPresenterTest >> setUp [

	super setUp.
	repository := RiMatchingRepositoryStub new.
	presenter := RiRepositoryCommitsPresenter newApplication: SpApplication new.
	presenter model: repository
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testAddPinPinsOnlyTheGivenCommit [

	| commit |
	commit := RiCommitStub new.
	presenter actionAddPin: commit.
	self assert: (presenter isPinned: commit).
	self deny: (presenter isPinned: RiCommitStub new).
	self assert: presenter pinDiffModels size equals: 1
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testJumpInSearchResultsMovesTheSelection [

	| table first second other |
	first := RiCommitStub new.
	second := RiCommitStub new.
	other := RiCommitStub new.
	table := presenter instVarNamed: 'table'.
	table
		items: {
			other.
			first.
			second };
		selectItem: other.
	presenter showSearchResults: {
		first.
		second }.
	self assertCollection: presenter selectedElements hasSameElements: { first }.
	presenter actionJumpToNextInSearchResults.
	self assertCollection: presenter selectedElements hasSameElements: { second }.
	presenter actionJumpToNextInSearchResults.
	self assertCollection: presenter selectedElements hasSameElements: { first }.
	presenter actionJumpToPreviousInSearchResults.
	self assertCollection: presenter selectedElements hasSameElements: { second }
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testMenuOfACommitOffersOnlyWhatTheBackendCanDo [
	"The default repository can neither browse code nor check out, so the menu must not offer it."

	| commit names |
	commit := RiCommitStub basicNew
		          initializeWithRepository: repository;
		          yourself.
	commit addMark: ((RiBranchMark shortname: 'main')
		 beLocal;
		 yourself).

	names := self menuItemNamesFor: commit.

	self assertCollection: names hasSameElements: #( 'Pin commit (to diff from it)' 'Go to future' 'Go to past' 'Inspect' )
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testPullRequestsButtonIsDisabledWhenTheBackendHasNone [

	presenter refreshOnScopeDropDown.

	self deny: presenter fetchPullRequestsButton isEnabled
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testRefreshUncommittedElementsKeepsTheSelectedCommit [

	| commit notified |
	commit := self newCommitWithId: 'abc'.
	repository elements: { commit }.
	presenter refreshOnScopeDropDown.
	self assertCollection: presenter selectedElements hasSameElements: { commit }.
	notified := false.
	presenter whenSelectionChangedDo: [ :selectedElements | notified := true ].
	repository elementsOfNextRefresh: {
		(RiUncommitedWorkingCopy new referenceCommit: commit).
		commit }.

	presenter refreshUncommittedElements.

	self assert: (presenter instVarNamed: 'table') items size equals: 2.
	self assertCollection: presenter selectedElements hasSameElements: { commit }.
	self deny: notified
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testRefreshUncommittedElementsSelectsTheFirstCommitWhenNothingIsUncommittedAnymore [

	| commit shownElements |
	commit := self newCommitWithId: 'abc'.
	repository elements: {
		(RiUncommitedWorkingCopy new referenceCommit: commit).
		commit }.
	presenter refreshOnScopeDropDown.
	presenter whenSelectionChangedDo: [ :selectedElements | shownElements := selectedElements ].
	repository elementsOfNextRefresh: { commit }.

	presenter refreshUncommittedElements.

	self assertCollection: shownElements hasSameElements: { commit }
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testRefreshUncommittedElementsShowsTheNewUncommittedChanges [

	| commit newUncommitted shownElements |
	commit := self newCommitWithId: 'abc'.
	newUncommitted := RiUncommitedWorkingCopy new referenceCommit: commit.
	repository elements: {
		(RiUncommitedWorkingCopy new referenceCommit: commit).
		commit }.
	presenter refreshOnScopeDropDown.
	presenter whenSelectionChangedDo: [ :selectedElements | shownElements := selectedElements ].
	repository elementsOfNextRefresh: {
		newUncommitted.
		commit }.

	presenter refreshUncommittedElements.

	self assert: shownElements size equals: 1.
	self assert: shownElements first identicalTo: newUncommitted
]

{ #category : 'tests' }
RiRepositoryCommitsPresenterTest >> testRemovePinUnpinsTheCommit [

	| commit |
	commit := RiCommitStub new.
	presenter actionAddPin: commit.
	presenter actionRemovePin: commit.
	self deny: (presenter isPinned: commit).
	self assertEmpty: presenter pinDiffModels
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
RiRepositoryCommitsPresenterTest >> testSearchCommitsKeepsTheResults [

	| search commit |
	commit := RiCommitStub new.
	search := RiCommitSearch new.
	search commitId: 'abc'.
	repository results: { commit }.
	self deny: presenter hasSearchResults.
	presenter searchCommits: search.
	self waitUntil: [ presenter hasSearchResults ].
	self assert: (presenter searchResultIncudes: commit)
]

{ #category : 'private' }
RiRepositoryCommitsPresenterTest >> waitUntil: aBlock [
	"The presenter shows its results with #defer:, which the UI process runs. When the tests run in this process, as from DrTests, nobody else can run what is deferred while I wait, so I do it."

	50 timesRepeat: [
		aBlock value ifTrue: [ ^ self ].
		(Delay forMilliseconds: 100) wait.
		Processor activeProcess == UIManager default uiProcess ifTrue: [ MorphicRenderLoop new doOneCycle ] ].
	self fail: 'Timeout waiting for the search results'
]
