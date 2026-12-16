"
I am a presenter to browse a repository.

I'll display the list of commits of the project (including a virtual commit of uncommited changes), info on the selected commit and a visualization to see the diff of this commit (to its parent or to some pinned commits).

My model is the `RiRepository` to browse. `RitaBrowserPresenter>>#newRepositoryPageFor:` creates me, and sends `#rootModel:` before `#model:`.

## Variables

### Instance variables

- **repositoryCommitsPresenter** (`RiRepositoryCommitsPresenter`): the list of commits, which also keeps the pins.
- **commitDetailsWidget** (`SpTextPresenter`): the info on the selected commit.
- **notebook** (`SpNotebookPresenter`): one page per diff of the selection.
- **rootModel** (`RiRootModel`): keeps the choices shared by all the diffs, given to each diff page.
"
Class {
	#name : 'RiRepositoryPresenter',
	#superclass : 'RiPresenter',
	#instVars : [
		'commitDetailsWidget',
		'repositoryCommitsPresenter',
		'notebook',
		'rootModel'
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
		  rootModel: rootModel;
		  expandedIceNodes: expandedNodes;
		  model: iceDiff;
		  yourself
]

{ #category : 'initialization' }
RiRepositoryPresenter >> initialize [

	super initialize.
	rootModel := RiRootModel new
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
	"Stop following the settings and the repository. The subscriptions are weak, but something may still reference me after the page is closed, and I would build the diffs again at each change."

	super pageClosed.
	RiSettings announcer unsubscribe: self.
	model supportsUncommittedChanges ifTrue: [
		model stopFollowingModifications.
		model announcer unsubscribe: repositoryCommitsPresenter ]
]

{ #category : 'updating' }
RiRepositoryPresenter >> refreshOnModelUpdate [

	repositoryCommitsPresenter model: model.
	model supportsUncommittedChanges ifTrue: [
		model announcer weak when: RiRepositoryModified send: #refreshOnRepositoryModified to: repositoryCommitsPresenter.
		model followModifications ]
]

{ #category : 'updating' }
RiRepositoryPresenter >> refreshOnSettingsChanged [
	"Build the diffs of the selection again, with the new settings."

	self selectElements: repositoryCommitsPresenter selectedElements
]

{ #category : 'accessing' }
RiRepositoryPresenter >> repository [

	^ model
]

{ #category : 'private' }
RiRepositoryPresenter >> riElementFor: aCollectionOfRiElement [
	"One selected element stays itself, several of them become a composite."

	^ aCollectionOfRiElement size = 1
		  ifTrue: [ aCollectionOfRiElement first ]
		  ifFalse: [ RiCompositeElement of: aCollectionOfRiElement ]
]

{ #category : 'accessing' }
RiRepositoryPresenter >> rootModel: aRiRootModel [
	"Set the model that keeps the choices shared by all the diffs. Send me before #model:."

	rootModel := aRiRootModel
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
