"
I am the root presenter of Rita. 

I'll open on a list of repositories that are accessible in `Iceberg`. When the user select one of the repository, I'll open a tab displaying some details on the repository such as its history and a visualization of changes applied on the project. 

Visualization can be a powerful tool compared to text in order to review the impact of a change.

TODOX Document the spawn pages (for now I do not know what they are)
"
Class {
	#name : 'RitaBrowserPresenter',
	#superclass : 'RiPresenter',
	#instVars : [
		'notebook'
	],
	#category : 'Rita-UI-Spec-Base',
	#package : 'Rita-UI',
	#tag : 'Spec-Base'
}

{ #category : 'accessing' }
RitaBrowserPresenter class >> defaultPreferredExtent [

	^ 1000 @ 800
]

{ #category : 'examples' }
RitaBrowserPresenter class >> open [
	<script>

	^ self openWithApplication: RiSpApplication new
]

{ #category : 'examples' }
RitaBrowserPresenter class >> openWithApplication: aSpApplication [

	^ (self newApplication: aSpApplication) open
]

{ #category : 'accessing' }
RitaBrowserPresenter class >> taskbarIconName [

	^ #git
]

{ #category : 'accessing' }
RitaBrowserPresenter class >> worldMenuItemOn: aBuilder [

	<worldMenu>
	(aBuilder item: 'Rita')
		parent: #Tools;
		label: 'Git changes visualizer - Rita';
		action: [ self open ];
		icon: (self iconNamed: self taskbarIconName);
		help: 'I am a tool that helps developers to understand code changes in a git repository.';
		order: 1
]

{ #category : 'initialization' }
RitaBrowserPresenter >> connectPresenters [

	super connectPresenters.
	notebook whenPageRemovedDo: [ :page | self pageClosed: page ]
]

{ #category : 'layout' }
RitaBrowserPresenter >> defaultLayout [
	^ SpBoxLayout newVertical
		add: notebook;
"		add:
			(SpBoxLayout newHorizontal
				add: checkbox withConstraints: [ :constraints | constraints width: 20 ];
				add: 'Show dynamic presenter')
			withConstraints: [ :constraints | constraints height: self labelHeight ];"
		yourself
]

{ #category : 'initialization' }
RitaBrowserPresenter >> initialize [

	super initialize.

	self model: RiRootModel newWithRegisteredRepositories
]

{ #category : 'initialization' }
RitaBrowserPresenter >> initializePresenters [

	super initializePresenters.
	notebook := self newNotebook.
	notebook addPage: self newHomePage
]

{ #category : 'initialization' }
RitaBrowserPresenter >> initializeWindow: aWindow [

	super initializeWindow: aWindow.

	aWindow whenClosedDo: [
		notebook pages do: [ :page | self pageClosed: page ].
		self releaseAllRepositories ]
]

{ #category : 'private' }
RitaBrowserPresenter >> newHomePage [

	^ SpNotebookPage title: 'Home' icon: (self iconNamed: #home) provider: [
			  RiRepositoryListPresenter new
				  model: model repositories;
				  whenOpeningRepositoryDo: [ :aRiRepository | self openRepository: aRiRepository ];
				  yourself ]
]

{ #category : 'private' }
RitaBrowserPresenter >> newRepositoryPageFor: aRiRepository [

	^ SpNotebookPage title: aRiRepository name icon: (self iconNamed: #git) provider: [
			  RiRepositoryPresenter new
				  model: {
						  (#repository -> aRiRepository).
						  (#root -> model) } asDictionary;
				  yourself ]
]

{ #category : 'private' }
RitaBrowserPresenter >> openRepository: aRiRepository [
	"Ensure a notebook's page is open (and selected)."

	| page |
	notebook pages
		detect: [ :each | each activePresenter isForRepository: aRiRepository ]
		ifFound: [ :foundPage | ^ notebook selectPage: foundPage ].

	page := self newRepositoryPageFor: aRiRepository.
	page beCloseable.
	notebook
		addPage: page;
		selectPage: page
]

{ #category : 'private' }
RitaBrowserPresenter >> pageClosed: aSpNotebookPage [
	"Tell the presenter of a closed page. There is none when the page was never shown."

	aSpNotebookPage activePresenter ifNotNil: [ :presenter | presenter pageClosed ]
]

{ #category : 'private' }
RitaBrowserPresenter >> releaseAllRepositories [
	"Release the libgit2 handles of all my repositories, when the window closes. Repositories without an open handle are left alone.
	This is used to free memory"

	model repositories do: [ :repository | repository release ]
]

{ #category : 'initialization' }
RitaBrowserPresenter >> windowTitle [

	^ 'Git History Explorer'
]
