"
I am a presenter to browse a repository.

I'll display the list of commits of the project (including a virtual commit of uncommited changes), info on the selected commit and a visualization to see the diff of this commit (to its parent or to some pinned commits).


"
Class {
	#name : 'RiRepositoryPresenter',
	#superclass : 'RiPresenter',
	#instVars : [
		'commitDetailsWidget',
		'repositoryCommitsPresenter',
		'notebook'
	],
	#category : 'Rita-UI-Spec-Repository',
	#package : 'Rita-UI',
	#tag : 'Spec-Repository'
}

{ #category : 'private' }
RiRepositoryPresenter >> addPageFor: aRiDiffModel to: targetRiElement [

	notebook addPage: (SpNotebookPage title: aRiDiffModel title icon: aRiDiffModel icon provider: [ self diffPresenterFor: aRiDiffModel to: targetRiElement ])
]

{ #category : 'initialization' }
RiRepositoryPresenter >> connectPresenters [

	super connectPresenters.
	repositoryCommitsPresenter whenSelectionChangedDo: [ :selectedRiElements | self selectElements: selectedRiElements ].
	RiSettings announcer weak when: RiSettingsChanged send: #refreshOnSettingsChanged to: self.

	"Bindings are not added before building."
	self whenBuiltDo: [
		self
			bindKeyCombination: $n meta toAction: [ self currentFullDiffPresenterIfPresent: [ :fullDiffPresenter | fullDiffPresenter selectNextIceNode ] ];
			bindKeyCombination: $b meta toAction: [ self currentFullDiffPresenterIfPresent: [ :fullDiffPresenter | fullDiffPresenter selectBackIceNode ] ] ]
]

{ #category : 'private' }
RiRepositoryPresenter >> currentFullDiffPresenterIfPresent: aBlockClosure [

	^ aBlockClosure value: notebook selectedPage activePresenter
]

{ #category : 'layout' }
RiRepositoryPresenter >> defaultLayout [

	^ SpPanedLayout newHorizontal
		  positionOfSlider: repositoryCommitsPresenter presenterWidthInPercent percent;
		  add: repositoryCommitsPresenter;
		  add: (SpPanedLayout newVertical
				   positionOfSlider: 0.07;
				   add: commitDetailsWidget;
				   add: notebook;
				   yourself);
		  yourself
]

{ #category : 'private' }
RiRepositoryPresenter >> diffPresenterFor: aRiDiffModel to: targetRiElement [

	| scope iceDiff expandedNodes |
	scope := RiSettings newUnchangedEntitiesScope.
	iceDiff := aRiDiffModel iceDiffFrom: targetRiElement showing: scope.

	"Using an identity set because we will look a lot in this collection and elements are slow to compare since they also compare their children. Identity comparison is much much faster.
	If you need to change this one day, do a profiling on big repositories with a commit updating a lot of elements at once (like the merge of a big pull request)."
	expandedNodes := IdentitySet withAll: (Array streamContents: [ :stream |
		                  iceDiff tree withAllChildrenDo: [ :each |
			                  (scope foldsUnchangedPackages and: [ each value definition isPackageDefinition and: [ each hasChanges not ] ]) ifFalse: [ stream nextPut: each ] ] ]).

	^ (self instantiate: RiFullDiffPresenter)
		  expandedIceNodes: expandedNodes;
		  model: (model copy
			   at: #iceDiff put: iceDiff;
			   yourself);
		  yourself
]

{ #category : 'initialization' }
RiRepositoryPresenter >> initializePresenters [

	super initializePresenters.
	repositoryCommitsPresenter := self instantiate: RiRepositoryCommitsPresenter.
	commitDetailsWidget := self newText
		                       beNotEditable;
		                       yourself.
	notebook := self newNotebook
]

{ #category : 'testing' }
RiRepositoryPresenter >> isForRepository: aRiRepository [

	^ aRiRepository = self repository
]

{ #category : 'updating' }
RiRepositoryPresenter >> pageClosed [
	"Stop following the settings. The subscription is weak, but something may still reference me after the page is closed, and I would build the diffs again at each change of the settings."

	super pageClosed.
	RiSettings announcer unsubscribe: self
]

{ #category : 'updating' }
RiRepositoryPresenter >> refreshOnModelUpdate [

	repositoryCommitsPresenter model: model
]

{ #category : 'updating' }
RiRepositoryPresenter >> refreshOnSettingsChanged [
	"Build the diffs of the selection again, with the new settings."

	self selectElements: repositoryCommitsPresenter selectedElements
]

{ #category : 'accessing' }
RiRepositoryPresenter >> repository [

	^ self model at: #repository
]

{ #category : 'private' }
RiRepositoryPresenter >> riElementFor: aCollectionOfRiElement [
	"One selected element stays itself, several of them become a composite."

	^ aCollectionOfRiElement size = 1
		  ifTrue: [ aCollectionOfRiElement first ]
		  ifFalse: [ RiCompositeElement of: aCollectionOfRiElement ]
]

{ #category : 'initialization' }
RiRepositoryPresenter >> selectElements: aCollectionOfRiElement [
	"When the selection changes I reset the notebook and add the pages related to the selection: a single element gets its parent and pin pages, a range of elements gets one single cumulative page. I also update the commit details widget to display the right info"

	| selectedRiAbstractElement |
	aCollectionOfRiElement ifEmpty: [ ^ self ].
	selectedRiAbstractElement := self riElementFor: aCollectionOfRiElement.
	notebook removeAll.
	(selectedRiAbstractElement diffModelsWithPins: repositoryCommitsPresenter pinDiffModels) do: [ :diffModel | self addPageFor: diffModel to: selectedRiAbstractElement ].
	notebook pages ifNotEmpty: [ notebook selectPage: notebook pages first ].
	commitDetailsWidget text: selectedRiAbstractElement commitText
]
