"
I check that the page of a repository gets its repository and the root model of the browser, and follows the settings of Rita only while it is open. No window is opened: the page shows a `RiMatchingRepositoryStub`, which has no commits.

## Variables

### Instance variables

- **browser** (`RitaBrowserPresenter`): the browser under test, with the page of one repository open.
- **page** (`SpNotebookPage`): the page of the repository.
- **repository** (`RiMatchingRepositoryStub`): the repository of the page.
"
Class {
	#name : 'RitaBrowserPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'browser',
		'page',
		'repository'
	],
	#category : 'Rita-UI-Tests-Spec2-Repository',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Repository'
}

{ #category : 'helpers' }
RitaBrowserPresenterTest >> notebook [

	^ browser instVarNamed: 'notebook'
]

{ #category : 'helpers' }
RitaBrowserPresenterTest >> pageFollowsTheSettings [

	^ RiSettings announcer hasSubscriber: page activePresenter
]

{ #category : 'running' }
RitaBrowserPresenterTest >> setUp [

	super setUp.
	repository := RiMatchingRepositoryStub new.
	browser := RitaBrowserPresenter newApplication: RiSpApplication new.
	"A page has no presenter until it is shown."
	self notebook pages first retrievePresenter.
	browser openRepository: repository.
	page := self notebook pages last.
	page retrievePresenter
]

{ #category : 'running' }
RitaBrowserPresenterTest >> tearDown [

	RiSettings announcer unsubscribe: page activePresenter.
	super tearDown
]

{ #category : 'tests' }
RitaBrowserPresenterTest >> testClosedPageStopsFollowingTheRepository [

	| otherRepository otherPage |
	otherRepository := RiMatchingRepositoryStub new
		                   supportsUncommittedChanges: true;
		                   yourself.
	browser openRepository: otherRepository.
	otherPage := self notebook pages last.
	otherPage retrievePresenter.
	self assert: otherRepository isFollowed.
	self assert: otherRepository announcer numberOfSubscriptions equals: 1.

	self notebook removePage: otherPage.

	self deny: otherRepository isFollowed.
	self assert: otherRepository announcer numberOfSubscriptions equals: 0
]

{ #category : 'tests' }
RitaBrowserPresenterTest >> testClosedPageStopsFollowingTheSettings [

	self assert: self pageFollowsTheSettings.

	self notebook removePage: page.

	self deny: self pageFollowsTheSettings
]

{ #category : 'tests' }
RitaBrowserPresenterTest >> testClosedWindowStopsFollowingTheSettings [

	| window |
	window := browser asWindow.
	self assert: self pageFollowsTheSettings.

	window windowClosed.

	self deny: self pageFollowsTheSettings
]

{ #category : 'tests' }
RitaBrowserPresenterTest >> testClosingAPageNeverShown [

	browser openRepository: RiMatchingRepositoryStub new.

	self notebook removePage: self notebook pages last.

	self assert: self notebook pages last identicalTo: page
]

{ #category : 'tests' }
RitaBrowserPresenterTest >> testOpeningARepositoryTwiceKeepsOnePage [

	| pageCount |
	pageCount := self notebook pages size.

	browser openRepository: repository.

	self assert: self notebook pages size equals: pageCount
]

{ #category : 'tests' }
RitaBrowserPresenterTest >> testPageDoesNotFollowARepositoryWithoutUncommittedChanges [

	self deny: repository isFollowed.
	self assert: repository announcer numberOfSubscriptions equals: 0
]

{ #category : 'tests' }
RitaBrowserPresenterTest >> testPageGetsTheRepositoryAndTheRootModel [

	self assert: page activePresenter repository identicalTo: repository.
	self assert: (page activePresenter instVarNamed: 'rootModel') identicalTo: browser model
]
