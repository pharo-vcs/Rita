"
I am the page of a diff: the canvas on the left, and on the right the tree of the changes above the source of the selected one.

I keep the canvas and the tree in step. They show the same nodes and do not know each other: each one tells me what the user did through its `when...Do:` methods, and I pass it on to the other. The tree owns the expansion, so a double-click on the canvas asks the tree to fold or unfold the node, and the canvas is then rebuilt.

My model is the `RiceDiff` to show. I give the canvas and the tree the same `RiDiffQuery` on it. `RiRepositoryPresenter>>#diffPresenterFor:to:` creates me, and sends `#rootModel:` and `#expandedIceNodes:`, the nodes unfolded at first, before `#model:`.

## Variables

### Instance variables

- **torchDiffPresenter** (`RiTorchDiffPresenter`): the canvas.
- **treeDiffPresenter** (`RiTreeDiffPresenter`): the tree, which keeps the unfolded and the unchecked nodes.
- **rootModel** (`RiRootModel`): keeps the choices shared by all the diffs, and announces the selected nodes.
- **sourceDiffWidget** (`SpDiffPresenter`): the source of the selected node, compared with its former contents.
"
Class {
	#name : 'RiFullDiffPresenter',
	#superclass : 'RiPresenter',
	#instVars : [
		'torchDiffPresenter',
		'treeDiffPresenter',
		'sourceDiffWidget',
		'rootModel'
	],
	#category : 'Rita-UI-Spec-Diff',
	#package : 'Rita-UI',
	#tag : 'Spec-Diff'
}

{ #category : 'actions' }
RiFullDiffPresenter >> collapseAll [

	model tree childrenDo: [ :iceNode |
		treeDiffPresenter
			selectIceNode: iceNode;
			doCollapseWithAllChildren ]
]

{ #category : 'initialization' }
RiFullDiffPresenter >> connectPresenters [
	"The canvas never folds or unfolds a node itself: it asks the tree, which then tells that the expanded nodes changed."

	super connectPresenters.

	treeDiffPresenter
		whenNodeSelectedDo: [ :iceNode | self selectIceNode: iceNode ];
		whenNodesHighlightedDo: [ :iceNodes | self highlightIceNodes: iceNodes ];
		whenExpandedIceNodesChangedDo: [ self refreshOnExpandedIceNodesChanged ];
		whenCheckedSelectionChangedDo: [ self refreshShadows ].

	torchDiffPresenter
		whenNodeSelectedDo: [ :iceNode | self selectIceNode: iceNode ];
		whenNodesHighlightedDo: [ :iceNodes | self highlightIceNodes: iceNodes ];
		whenNodeExpandToggledDo: [ :iceNode | self toggleExpandIceNode: iceNode ];
		whenNodeMenuRequestedDo: [ :iceNode | self openMenuOfIceNode: iceNode ];
		whenExpandAllDo: [ self expandAll ];
		whenCollapseAllDo: [ self collapseAll ]
]

{ #category : 'layout' }
RiFullDiffPresenter >> defaultLayout [

	^ SpPanedLayout newHorizontal
		  positionOfSlider: 75 percent;
		  add: torchDiffPresenter;
		  add: (SpPanedLayout newVertical
				   positionOfSlider: 50 percent;
				   add: treeDiffPresenter;
				   add: sourceDiffWidget;
				   yourself);
		  yourself
]

{ #category : 'actions' }
RiFullDiffPresenter >> expandAll [

	model tree childrenDo: [ :iceNode |
		treeDiffPresenter
			selectIceNode: iceNode;
			doExpandWithAllChildren ]
]

{ #category : 'accessing' }
RiFullDiffPresenter >> expandedIceNodes: anIdentitySet [
	"Set the nodes unfolded at first. Send me before #model:."

	treeDiffPresenter expandedIceNodes: anIdentitySet
]

{ #category : 'actions' }
RiFullDiffPresenter >> highlightIceNodes: iceNodes [

	treeDiffPresenter highlightIceNode: iceNodes.
	torchDiffPresenter highlightIceNode: iceNodes
]

{ #category : 'initialization' }
RiFullDiffPresenter >> initialize [

	super initialize.
	rootModel := RiRootModel new
]

{ #category : 'initialization' }
RiFullDiffPresenter >> initializePresenters [

	torchDiffPresenter := self instantiate: RiTorchDiffPresenter.
	treeDiffPresenter := self instantiate: RiTreeDiffPresenter.
	sourceDiffWidget := self newDiff.

	sourceDiffWidget
		showOnlyDestination: true;
		showOptions: false
]

{ #category : 'private' }
RiFullDiffPresenter >> nodesToIterate [

	^ treeDiffPresenter model allLeafChildren
]

{ #category : 'actions' }
RiFullDiffPresenter >> openMenuOfIceNode: iceNode [
	"The canvas shows the menu of the tree, which acts on the selected node."

	self selectIceNode: iceNode.
	treeDiffPresenter contextMenuForTable openWithSpecAtPointer
]

{ #category : 'updating' }
RiFullDiffPresenter >> refreshOnExpandedIceNodesChanged [

	torchDiffPresenter refreshOnModelUpdate.
	treeDiffPresenter refreshOnCheckedIceNodesChanged
]

{ #category : 'updating' }
RiFullDiffPresenter >> refreshOnModelUpdate [
	"The canvas and the tree share one query, so that they show the same nodes."

	| query |
	query := RiDiffQuery new
		         diff: model;
		         onlyConsiderChanged: rootModel considerOnlyChanged;
		         yourself.

	torchDiffPresenter
		rootModel: rootModel;
		expandedIceNodes: treeDiffPresenter expandedIceNodes;
		model: query.
	treeDiffPresenter model: query
]

{ #category : 'updating' }
RiFullDiffPresenter >> refreshShadows [
	"Shadow on the canvas the nodes unchecked in the tree."

	torchDiffPresenter shadowIceNodes: treeDiffPresenter shadowedIceNodes
]

{ #category : 'accessing' }
RiFullDiffPresenter >> rootModel: aRiRootModel [
	"Set the model that keeps the choices shared by all the diffs, and to which I tell the selected nodes. Send me before #model:."

	rootModel := aRiRootModel
]

{ #category : 'actions' }
RiFullDiffPresenter >> selectBackIceNode [
	| iceNodes index iceNode |
	iceNodes := self nodesToIterate.
	iceNodes ifEmpty: [ ^self ].
	iceNode := treeDiffPresenter selectedIceNode
		ifNil: [ iceNodes first.] 
		ifNotNil: [ :currentIceNode |
			index := iceNodes detectIndex: [ :each |
				each == currentIceNode ] ifNone: [ 1 ].
			index = 1 ifTrue: [
				^ self inform: 'At start' ].
			iceNodes at: index - 1 ].

	self selectIceNode: iceNode
]

{ #category : 'initialization' }
RiFullDiffPresenter >> selectIceNode: iceNode [

	iceNode ifNil: [ ^ self ].
	rootModel announceAction: #select iceNode: iceNode.

	treeDiffPresenter selectIceNode: iceNode.
	torchDiffPresenter selectIceNode: iceNode.

	"The widget only shows its right text, which must be the current contents of the entity."
	sourceDiffWidget
		leftText: iceNode value oldContents;
		rightText: iceNode value contents
]

{ #category : 'actions' }
RiFullDiffPresenter >> selectNextIceNode [
	| iceNodes index iceNode |
	iceNodes := self nodesToIterate.
	iceNodes ifEmpty: [ ^self ].
	iceNode := treeDiffPresenter selectedIceNode
		ifNil: [ iceNodes first ] 
		ifNotNil: [ :currentIceNode |
			index := iceNodes detectIndex: [ :each |
				each == currentIceNode ] ifNone: [ 0 ].
			index = iceNodes size ifTrue: [
				^ self inform: 'At end' ].
			iceNodes at: index + 1 ].

	self selectIceNode: iceNode
]

{ #category : 'actions' }
RiFullDiffPresenter >> toggleExpandIceNode: iceNode [

	treeDiffPresenter
		selectIceNode: iceNode;
		doToggleExpandOneLevel
]
