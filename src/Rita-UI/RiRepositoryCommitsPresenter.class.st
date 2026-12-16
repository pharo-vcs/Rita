"
I am a presenter displaying the list of commits (and their info) for a `RiRepository`.

I display information such as the commit SHA, the author and the date, with the git tree (Hiedra) and the marks (branches, tags, pins and working copy) in the last column.

The commits can be restricted to a scope selected in my scope drop down:
- the local clone (the whole history),
- a branch,
- a tag (a release: the commits from the previous release, exclusive, up to the tag, inclusive),
- a pull request (the commits of its range, from its merge base to its head).

Selecting a scope fills my table with the elements of that scope (see `RiScope>>elementsIn:`).

The local clone, branch and tag scopes come directly from the repository marks. Pull requests require the GitHub API and a slow network request, so I do not fetch them by default: the button at the right of the scope drop down fetches them in the background and adds one scope per open pull request. That button is only enabled for the repositories that support pull requests (see `RiRepository>>#supportsPullRequests`), and it is disabled once the pull requests are fetched.

I also have a toolbar with some actions such as a search, previous, next...

My model is the `RiRepository`. I keep the pinned commits and the results of the last search. `RiRepositoryPresenter` asks me the pins to add a page of diff for each of them. A refresh keeps the pins and forgets the search results.

When the repository announces a `RiRepositoryModified`, I update the uncommitted changes of my list and keep the selection. The diffs are built again only when the uncommitted changes are selected, or when a selected element disappeared.

## Variables

### Instance variables

- **table** (`SpTablePresenter`): the list of the commits.
- **rowBuilder** (`RiElementRowBuilder`): builds the cells of the table that show the graph and the marks.
- **actionBar** (`SpActionBarPresenter`): the toolbar.
- **cleanSearchButton** (`SpButtonPresenter`): forgets the search results.
- **nextJumpToNextButton** (`SpButtonPresenter`): selects the next search result.
- **nextJumpToPreviousButton** (`SpButtonPresenter`): selects the previous search result.
- **avatarByEmail** (`Dictionary of String to Form`): the avatars already downloaded, by the email of the author.
- **presenterWidthInPercent** (`Integer`): the width I take in the repository page: 15, or 75 once enlarged by the user.
- **scopeDropDown** (`SpDropListPresenter`): the list of the scopes.
- **pullRequests** (`Collection of RiPullRequest`): the open pull requests, nil until the user fetches them.
- **fetchPullRequestsButton** (`SpButtonPresenter`): fetches the pull requests.
- **fetchingPullRequests** (`Boolean`): whether the pull requests are being fetched in the background.
- **searchButton** (`SpButtonPresenter`): opens the search dialog.
- **pinDiffModels** (`OrderedCollection of RiPinDiffModel`): one model for each commit the user pinned.
- **searchResults** (`Collection of RiCommit`): the commits found by the last search, empty when there is none.
- **selectionChangedBlock** (`BlockClosure`): evaluated with the selected elements when their diffs have to be built: after a change of selection, or of the uncommitted changes selected.
- **isUpdatingElements** (`Boolean`): whether I am updating the list myself, in which case a change of selection is not notified.
- **isUpdatePending** (`Boolean`): whether an update of the uncommitted changes is already planned, so that many announcements in a row cause only one.
"
Class {
	#name : 'RiRepositoryCommitsPresenter',
	#superclass : 'RiPresenter',
	#instVars : [
		'table',
		'rowBuilder',
		'actionBar',
		'cleanSearchButton',
		'nextJumpToNextButton',
		'nextJumpToPreviousButton',
		'avatarByEmail',
		'presenterWidthInPercent',
		'scopeDropDown',
		'pullRequests',
		'fetchPullRequestsButton',
		'fetchingPullRequests',
		'searchButton',
		'pinDiffModels',
		'searchResults',
		'selectionChangedBlock',
		'isUpdatingElements',
		'isUpdatePending'
	],
	#category : 'Rita-UI-Spec-Repository',
	#package : 'Rita-UI',
	#tag : 'Spec-Repository'
}

{ #category : 'pin/unpin commits' }
RiRepositoryCommitsPresenter >> actionAddPin: aRiElement [

	pinDiffModels add: (RiPinDiffModel sourceRiElement: aRiElement).
	self refreshOnPinsUpdate
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> actionCleanSearchResults [

	searchResults := #(  ).
	self refreshOnSearchResultsUpdate
]

{ #category : 'actions' }
RiRepositoryCommitsPresenter >> actionFetchPullRequests [
	"Fetch the pull requests in the background, and add them to my scope drop down when done.
	I disable the button so the fetch is not started twice, and it stays disabled once the pull requests are loaded."

	fetchingPullRequests := true.
	fetchPullRequestsButton enabled: false.
	[ self fetchPullRequests ] future
		onSuccessDo: [ :fetchedPullRequests |
				fetchingPullRequests := false.
				pullRequests := fetchedPullRequests.
				self defer: [ self refreshOnScopeDropDown ] ];
		onFailureDo: [ :error |
				fetchingPullRequests := false.
				self defer: [
							self refreshOnFetchPullRequestsButton.
							self reportWarning: error ] ]
]

{ #category : 'actions' }
RiRepositoryCommitsPresenter >> actionForceRefresh [

	self invalidatePullRequests.
	self riRepository process.
	self refreshOnModelUpdate
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> actionJumpToNextInSearchResults [

	self selectRiElement: (table selection isEmpty ifTrue: [ searchResults first ] ifFalse: [ searchResults after: table selection selectedItem ifAbsent: [ searchResults first ] ])
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> actionJumpToPreviousInSearchResults [

	self selectRiElement: (table selection isEmpty ifTrue: [ searchResults last ] ifFalse: [ searchResults before: table selection selectedItem ifAbsent: [ searchResults last ] ])
]

{ #category : 'actions' }
RiRepositoryCommitsPresenter >> actionLoadBranch: aRiBranchMark [

	self riRepository
		checkoutBranch: aRiBranchMark;
		process.
	self refreshOnModelUpdate
]

{ #category : 'actions' }
RiRepositoryCommitsPresenter >> actionLoadCommit: aRiCommit [
	aRiCommit checkout.
	self riRepository process.
	self refreshOnModelUpdate.
]

{ #category : 'pin/unpin commits' }
RiRepositoryCommitsPresenter >> actionRemovePin: aRiElement [

	pinDiffModels removeAllSuchThat: [ :pinDiffModel | pinDiffModel sourceRiElement = aRiElement ].
	self refreshOnPinsUpdate
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> actionSearch [

	| searchPresenter |
	searchPresenter := self instantiate: RiRepositorySearchPresenter.
	searchPresenter openModal isCancelled ifTrue: [ ^ self ].
	searchPresenter checkIfInvalid: [ :message | ^ self inform: message ].
	self searchCommits: searchPresenter search
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> avatarFor: email [

	^ avatarByEmail at: email ifAbsentPut: [
			  | hash avatarUrl |
			  hash := (SHA256 hashMessage: email asByteArray) hex.
			  avatarUrl := 'https://www.gravatar.com/avatar/' , hash , '?d=identicon&s=200'.
			  (ImageReadWriter formFromStream: (ZnClient new get: avatarUrl) readStream) scaledToSize: 16 @ 16 ]
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> connectPresenters [

	super connectPresenters.

	scopeDropDown whenSelectedItemChangedDo: [ :scope | scope ifNotNil: [ self selectScope: scope ] ].
	table whenSelectionChangedDo: [ isUpdatingElements ifFalse: [ self notifySelectionChanged ] ]
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> contextMenuForGoToFuture: aRiElement [

	| menu |
	menu := self newMenu.

	aRiElement children do: [ :each |
		menu addItem: [ :item |
			item
				name: ('''{1}'' child commit' format: { each shortId });
				icon: (self iconNamed: #up);
				action: [ self selectRiElement: each ] ] ].

	aRiElement detectInAllChildren: [ :each | each marks isNotEmpty ] ifFound: [ :each |
		menu addItem: [ :item |
			item
				name: (self printStringForMarksOf: each);
				icon: (self iconNamed: #up);
				action: [ self selectRiElement: each ] ] ].

	^ menu
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> contextMenuForGoToPast: aRiElement [

	| menu |
	menu := self newMenu.

	aRiElement ancestors do: [ :each |
		menu addItem: [ :item |
			item
				name: ('''{1}'' parent commit' format: { each shortId });
				icon: (self iconNamed: #down);
				action: [ self selectRiElement: each ] ] ].

	aRiElement detectInAllAncestors: [ :each | each marks isNotEmpty ] ifFound: [ :each |
		menu addItem: [ :item |
			item
				name: (self printStringForMarksOf: each);
				icon: (self iconNamed: #down);
				action: [ self selectRiElement: each ] ] ].

	^ menu
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> contextMenuForTable [

	| menu selected |
	menu := self newMenu.

	selected := table selection selectedItem.

	menu addGroup: [ :aGroup |
		(self isPinned: selected)
			ifTrue: [
				aGroup addItem: [ :item |
					item
						name: 'Remove pin';
						icon: (self iconNamed: #breakpoint);
						action: [ self actionRemovePin: selected ] ] ]
			ifFalse: [
				aGroup addItem: [ :item |
					item
						name: 'Pin commit (to diff from it)';
						icon: (self iconNamed: #breakpoint);
						action: [ self actionAddPin: selected ] ] ] ].

	menu addItem: [ :item |
		item
			name: 'Go to future';
			icon: (self iconNamed: #up);
			subMenu: (self contextMenuForGoToFuture: selected) ].
	menu addItem: [ :item |
		item
			name: 'Go to past';
			icon: (self iconNamed: #down);
			subMenu: (self contextMenuForGoToPast: selected) ].

	menu addGroup: [ :aGroup | self fillCodeGroup: aGroup for: selected ].

	menu addGroup: [ :aGroup |
		aGroup addItem: [ :item |
			item
				name: 'Inspect';
				icon: (self iconNamed: #smallInspectIt);
				action: [ selected inspect ] ] ].

	^ menu
]

{ #category : 'layout' }
RiRepositoryCommitsPresenter >> defaultLayout [

	^ SpBoxLayout newVertical
		  add: (SpBoxLayout newHorizontal
				   add: scopeDropDown;
				   add: fetchPullRequestsButton expand: false fill: false;
				   yourself)
		  expand: false
		  fill: false
		  padding: 5;
		  add: table;
		  add: actionBar expand: false;
		  yourself
]

{ #category : 'private' }
RiRepositoryCommitsPresenter >> fetchPullRequests [

	^ self riRepository pullRequests
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> fetchPullRequestsButton [
	^ fetchPullRequestsButton
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> fillCodeGroup: aGroup for: aRiElement [
	"Add to aGroup the actions that browse the code of aRiElement or load it in the image, when the backend of the repository can do them. The uncommitted changes are already in the image, and only a local branch can be checked out."

	(self riRepository canBrowseCode and: [ aRiElement isUncommited not ]) ifTrue: [
		aGroup addItem: [ :item |
			item
				name: 'Browse code in this commit';
				icon: (self iconNamed: #open);
				action: [ aRiElement browseCode ] ] ].

	self riRepository canCheckout ifFalse: [ ^ self ].

	aRiElement marks select: [ :mark | mark isBranchMark and: [ mark isLocal ] ] thenDo: [ :mark |
		aGroup addItem: [ :item |
			item
				name: ('Checkout ''{1}'' branch (in IMAGE)' format: { mark shortname });
				action: [ self actionLoadBranch: mark ] ] ].

	aRiElement isUncommited ifFalse: [
		aGroup addItem: [ :item |
			item
				name: ('Checkout ''{1}'' commit (in IMAGE)' format: { aRiElement shortId });
				action: [ self actionLoadCommit: aRiElement ] ] ]
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> hasSearchResults [

	^ searchResults isNotEmpty
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> initialize [

	super initialize.

	avatarByEmail := Dictionary new.
	presenterWidthInPercent := 15.
	fetchingPullRequests := false.
	isUpdatingElements := false.
	isUpdatePending := false.
	selectionChangedBlock := [ :selectedRiElements |  ].
	pinDiffModels := OrderedCollection new.
	searchResults := #(  )
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> initializeActionBar [

	cleanSearchButton := self newButton
		                     label: 'Clean';
		                     iconName: #windowClose;
		                     help: 'Clean search results.';
		                     action: [ self actionCleanSearchResults ];
		                     addStyle: 'ritaNarrow';
		                     enabled: false;
		                     yourself.
	nextJumpToNextButton := self newButton
		                        iconName: #down;
		                        help: 'Jump to next commit in search results.';
		                        action: [ self actionJumpToNextInSearchResults ];
		                        addStyle: 'ritaNarrow';
		                        enabled: false;
		                        yourself.
	nextJumpToPreviousButton := self newButton
		                            iconName: #up;
		                            help: 'Jump to previous commit in search results.';
		                            action: [ self actionJumpToPreviousInSearchResults ];
		                            addStyle: 'ritaNarrow';
		                            enabled: false;
		                            yourself.

	searchButton := self newButton
		                label: 'Search';
		                iconName: #search;
		                help: 'Search in the commits of this repository.';
		                action: [ self actionSearch ];
		                yourself.

	actionBar := self newActionBar
		             add: searchButton;
		             add: nextJumpToNextButton;
		             add: nextJumpToPreviousButton;
		             add: cleanSearchButton;
		             addLast: (self newButton
			              iconName: #smallUpdate;
			              help: 'Process again this repository and reload the list of commits.';
			              action: [ self actionForceRefresh ];
			              addStyle: 'ritaNarrow';
			              yourself);
		             addLast: (self newButton
			              iconName: #changeUpdate;
			              help: 'Expands/Collapses the repository commit panel.';
			              action: [ "Expands or collapse the panel and rebuild my owner"
				              presenterWidthInPercent := presenterWidthInPercent = 15 ifTrue: [ 75 ] ifFalse: [ 15 ].
				              self owner layout: self owner defaultLayout ];
			              addStyle: 'ritaNarrow';
			              yourself);
		             yourself
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> initializePresenters [

	scopeDropDown := self newDropList.
	fetchPullRequestsButton := self newButton.

	self initializeTable.

	scopeDropDown
		display: [ :scope | scope label ];
		displayIcon: [ :scope | self iconNamed: scope iconName ];
		help: 'Restrict the displayed commits to a branch or a tag.'.

	fetchPullRequestsButton
		iconName: #down;
		help: 'Pull requests are not fetched by default because it is a slow network request. Click to fetch them.';
		action: [ self actionFetchPullRequests ];
		addStyle: 'ritaNarrow'.

	self initializeActionBar
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> initializeTable [

	rowBuilder := RiElementRowBuilder newForRepositoryPresenter: self.
	table := self newTable.
	table
		contextMenu: [ self contextMenuForTable ];
		addStyle: 'ritaTable';
		beResizable;
		beMultipleSelection;
		addColumn: (SpStringTableColumn new
			 title: 'Commit';
			 evaluated: [ :item | item shortId ];
			 width: 65;
			 yourself);
		addColumn: (SpStringTableColumn new
			 title: 'Comment';
			 evaluated: [ :item | item comment ];
			 width: 300;
			 isSortable: false;
			 yourself);
		addColumn: (SpStringTableColumn new
			 title: 'Date';
			 evaluated: [ :item | item dateAndTime ];
			 width: 70;
			 yourself);
		addColumn: (SpImageTableColumn new
			 title: 'Author';
			 evaluated: [ :item | self avatarFor: item authorEmail ];
			 width: 40;
			 yourself);
		addColumn: (SpImageTableColumn new
			 displayAlignment: [ :each | SpColumnAlignment left ];
			 evaluated: [ :item | rowBuilder morphAt: item ];
			 yourself).

	"The repository can have been modified since it was processed, when its page is closed then opened again."
	table whenBuiltDo: [ :ann |
		self riRepository refreshUncommittedElements.
		self refreshOnModelUpdate ]
]

{ #category : 'private' }
RiRepositoryCommitsPresenter >> invalidatePullRequests [

	pullRequests := nil
]

{ #category : 'pin/unpin commits' }
RiRepositoryCommitsPresenter >> isPinned: aRiElement [

	^ pinDiffModels anySatisfy: [ :pinDiffModel | pinDiffModel sourceRiElement = aRiElement ]
]

{ #category : 'private' }
RiRepositoryCommitsPresenter >> notifySelectionChanged [

	self selectedElements ifNotEmpty: [ :selectedRiElements | selectionChangedBlock value: selectedRiElements ]
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> pinDiffModels [
	"Answer a `RiPinDiffModel` for each commit the user pinned."

	^ pinDiffModels
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> presenterWidthInPercent [
	"I have a button to expand me in my parent via this variable."

	^ presenterWidthInPercent
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> printStringForMarksOf: aRiElement [
	^ String
		streamContents: [ :stream | 
			aRiElement marks
				do: [ :mark | stream << mark description ]
				separatedBy: [ stream << ', ' ] ]
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> pullRequests [
	"Answer the pull requests fetched so far, or nil if they were not fetched yet.
	They are not fetched by default: the user fetches them with the dedicated button."

	^ pullRequests
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> refreshOnAvatarsUpdate [

	self defer: [ table withAdapterDo: [ :anAdapter | anAdapter widget refresh ] ]
]

{ #category : 'refreshing' }
RiRepositoryCommitsPresenter >> refreshOnFetchPullRequestsButton [
	"Update the state of my fetch-pull-requests button: it is only usable for the repositories with pull requests, and only until they are fetched."

	self riRepository supportsPullRequests
		ifTrue: [
			fetchPullRequestsButton
				help: 'Pull requests are not fetched by default because it is a slow network request. Click to fetch them.';
				enabled: (pullRequests isNil and: [ fetchingPullRequests not ]) ]
		ifFalse: [
			fetchPullRequestsButton
				help: 'Fetching pull requests is only supported for repositories with a GitHub remote.';
				enabled: false ]
]

{ #category : 'updating' }
RiRepositoryCommitsPresenter >> refreshOnModelUpdate [

	self isBuilt ifFalse: [ ^ self ].

	self riRepository ensureProcessed.

	searchResults := #(  ).
	rowBuilder refresh.

	self refreshOnScopeDropDown.

	table items: self riRepository elements.
	self flag: #todo. "Maybe that if we had an element already selected we should keep the same selection?"
	table selectFirst
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> refreshOnPinsUpdate [
	"Refresh only the table to show the pins: the pages of the diffs will refresh on the next selection."

	self refreshOnAvatarsUpdate
]

{ #category : 'updating' }
RiRepositoryCommitsPresenter >> refreshOnRepositoryModified [
	"The repository can announce many modifications in a row, for example one for each loaded package, so I update my list once for all of them."

	isUpdatePending ifTrue: [ ^ self ].
	isUpdatePending := true.
	self defer: [
		isUpdatePending := false.
		self refreshUncommittedElements ]
]

{ #category : 'refreshing' }
RiRepositoryCommitsPresenter >> refreshOnScopeDropDown [
	"Fill my scope drop down with the scopes of my repository.
	I keep the current selection when I can: pull request scopes are appended at the end, so the other indices do not shift."

	| indexToSelect |
	self refreshOnFetchPullRequestsButton.
	indexToSelect := scopeDropDown selectedIndex max: 1.
	scopeDropDown items: self riScopes.
	scopeDropDown selectIndex: (indexToSelect min: scopeDropDown items size)
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> refreshOnSearchResultsUpdate [
	{	cleanSearchButton.
		nextJumpToPreviousButton.
		nextJumpToNextButton}
			do: [ :each | each enabled: self hasSearchResults ].

	"Redraw table cells"
	rowBuilder refresh.
]

{ #category : 'refreshing' }
RiRepositoryCommitsPresenter >> refreshUncommittedElements [
	"Update the uncommitted changes in my list without moving the user: the elements stay selected, and their diffs are built again only if they can be different."

	| selectedRiElements selectedIds |
	selectedRiElements := self selectedElements.
	selectedIds := selectedRiElements collect: [ :element | element id ] as: Set.
	self riRepository refreshUncommittedElements.
	searchResults ifNotEmpty: [ (self riRepository elements includes: searchResults first) ifFalse: [ self actionCleanSearchResults ] ].

	isUpdatingElements := true.
	[
		self refreshOnScopeDropDown.
		table selectItems: (table items select: [ :element | selectedIds includes: element id ]).
		table selectedItems ifEmpty: [ table selectFirst ] ] ensure: [ isUpdatingElements := false ].

	((selectedRiElements anySatisfy: [ :element | element isUncommited ]) or: [ table selectedItems size ~= selectedRiElements size ]) ifTrue: [ self notifySelectionChanged ]
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> riRepository [

	^ model
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> riScopes [
	"Answer the scopes the user can browse: the whole local clone, then every branch and every tag, then one scope per fetched pull request.
	Pull requests are not fetched by default: the user fetches them with the dedicated button.
	Each scope is a RiScope that knows its own label and icon."

	^ Array streamContents: [ :stream |
			  stream nextPut: RiLocalCloneScope new.
			  self riRepository elementMarks
				  select: [ :mark | mark isBranchMark or: [ mark isTagMark ] ]
				  thenDo: [ :mark | stream nextPut: (RiScope forMark: mark) ].
			  self pullRequests ifNotNil: [ :prs | prs do: [ :pullRequest | stream nextPut: (RiPullRequestScope pullRequest: pullRequest) ] ] ]
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> scopeDropDown [
	^ scopeDropDown
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> searchCommits: aRiCommitSearch [
	"Search in the background, because the search compares the commits with their parents and can take several seconds. The search button is disabled until the results are shown."

	searchButton enabled: false.
	[ self riRepository commitsMatching: aRiCommitSearch ] future
		onSuccessDo: [ :results | self defer: [ self showSearchResults: results ] ];
		onFailureDo: [ :error |
			self defer: [
				searchButton enabled: true.
				self reportWarning: error ] ]
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> searchResultIncudes: aRiElement [

	^ aRiElement isUncommited not and: [ searchResults includes: aRiElement ]
]

{ #category : 'actions' }
RiRepositoryCommitsPresenter >> selectRiElement: aRiElement [
	"Select only aRiElement. The table accepts several selected commits, and would otherwise add it to the selection."

	table
		unselectAll;
		selectItem: aRiElement scrollToSelection: true
]

{ #category : 'actions' }
RiRepositoryCommitsPresenter >> selectScope: aScope [
	"Fill the table with the commits that belong to aScope."

	| elements |
	elements := aScope elementsIn: self riRepository.
	table items: elements.
	rowBuilder refreshForElements: elements.
	table selectFirst
]

{ #category : 'accessing' }
RiRepositoryCommitsPresenter >> selectedElements [
	"Answer the selected elements in the order of the rows, the one `RiCompositeElement` expects."

	^ table items select: [ :element | table selectedItems includes: element ]
]

{ #category : 'search' }
RiRepositoryCommitsPresenter >> showSearchResults: aCollectionOfCommits [

	searchButton enabled: true.
	self inform: aCollectionOfCommits size asString , ' commits found'.
	searchResults := aCollectionOfCommits.
	self refreshOnSearchResultsUpdate.
	aCollectionOfCommits ifNotEmpty: [ self actionJumpToNextInSearchResults ]
]

{ #category : 'initialization' }
RiRepositoryCommitsPresenter >> whenSelectionChangedDo: aBlock [
	"The block receives all the selected elements, in the order the table lists them (newest first)."

	selectionChangedBlock := aBlock
]
