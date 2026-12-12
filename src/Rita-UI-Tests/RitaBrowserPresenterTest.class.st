"
I check that the page of a repository follows the settings of Rita only while it is open. No window is opened: the page shows a `RiMatchingRepositoryStub`, which has no commits.

## Variables

### Instance variables

- **browser** (`RitaBrowserPresenter`): the browser under test, with the page of one repository open.
- **page** (`SpNotebookPage`): the page of the repository.
"
Class {
	#name : 'RitaBrowserPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'browser',
		'page'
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
	browser := RitaBrowserPresenter newApplication: RiSpApplication new.
	"A page has no presenter until it is shown."
	self notebook pages first retrievePresenter.
	browser openRepository: RiMatchingRepositoryStub new.
	page := self notebook pages last.
	page retrievePresenter
]

{ #category : 'running' }
RitaBrowserPresenterTest >> tearDown [

	RiSettings announcer unsubscribe: page activePresenter.
	super tearDown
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
