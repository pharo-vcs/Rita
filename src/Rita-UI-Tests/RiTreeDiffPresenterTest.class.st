"
I check how `RiTreeDiffPresenter` keeps the expanded nodes shared with the canvas when the tree announces expansions and collapses, and which nodes it keeps unchecked.

The tree announces each item on its own, also the ancestors of a newly selected item, so an announcement must never change the nodes below the announced item.

## Variables

### Instance variables

- **presenter** (`RiTreeDiffPresenter`): the presenter under test, not built.
- **root** (`RiceNode`): the root of the tree.
- **parent** (`RiceNode`): a child of the root that has a child.
- **sibling** (`RiceNode`): another child of the root, without children.
- **child** (`RiceNode`): the child of `parent`.
- **expandedNodes** (`IdentitySet of RiceNode`): the expanded nodes shared with the canvas, all of them at the start.
- **refreshCount** (`Integer`): how many times the presenter asked to refresh the canvas.
"
Class {
	#name : 'RiTreeDiffPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter',
		'root',
		'parent',
		'sibling',
		'child',
		'expandedNodes',
		'refreshCount'
	],
	#category : 'Rita-UI-Tests-Spec2-Diff',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Diff'
}

{ #category : 'helpers' }
RiTreeDiffPresenterTest >> announce: anIceNode expanded: aBoolean [

	presenter updateExpandedIceNodesFrom: (SpTreeExpansionChanged new
		 items: { anIceNode };
		 expanded: aBoolean;
		 yourself)
]

{ #category : 'helpers' }
RiTreeDiffPresenterTest >> newNodeNamed: aSelector under: aParentNode [

	| operation |
	operation := RiceNoModification definition: (RiceMethodDefinition
		              className: #Foo
		              classIsMeta: false
		              protocol: 'tests'
		              name: aSelector
		              sourceCode: aSelector asString , ' ^ 1').
	^ aParentNode ifNil: [ RiceNode value: operation ] ifNotNil: [ aParentNode addChild: operation ]
]

{ #category : 'running' }
RiTreeDiffPresenterTest >> setUp [

	super setUp.
	root := self newNodeNamed: #root under: nil.
	parent := self newNodeNamed: #parent under: root.
	sibling := self newNodeNamed: #sibling under: root.
	child := self newNodeNamed: #child under: parent.
	expandedNodes := IdentitySet withAll: {
		                 root.
		                 parent.
		                 sibling.
		                 child }.
	refreshCount := 0.
	presenter := RiTreeDiffPresenter newApplication: SpApplication new.
	presenter
		whenExpandedIceNodesChangedDo: [ refreshCount := refreshCount + 1 ];
		expandedIceNodes: expandedNodes;
		model: (Dictionary new
			 at: #iceDiff put: (RiceDiff basicNew
				  instVarNamed: #tree put: root;
				  yourself);
			 yourself)
]

{ #category : 'tests' }
RiTreeDiffPresenterTest >> testCheckAlsoChecksTheParents [

	presenter doUncheck: parent.

	presenter doCheck: child.

	self assertEmpty: presenter shadowedIceNodes
]

{ #category : 'tests' }
RiTreeDiffPresenterTest >> testCheckedSelectionChangeIsAnnouncedAfterTheUpdate [

	| uncheckedNodes |
	presenter whenCheckedSelectionChangedDo: [ uncheckedNodes := presenter shadowedIceNodes copy ].

	presenter doUncheck: sibling.

	self assertCollection: uncheckedNodes hasSameElements: { sibling }
]

{ #category : 'tests' }
RiTreeDiffPresenterTest >> testCollapseOnlyRemovesTheAnnouncedNode [

	self announce: parent expanded: false.

	self deny: (expandedNodes includes: parent).
	self assert: (expandedNodes includes: child).
	self assert: expandedNodes size equals: 3
]

{ #category : 'tests' }
RiTreeDiffPresenterTest >> testExpandOnlyAddsTheAnnouncedNode [

	expandedNodes
		remove: parent;
		remove: child.

	self announce: parent expanded: true.

	self assert: (expandedNodes includes: parent).
	self deny: (expandedNodes includes: child)
]

{ #category : 'tests' }
RiTreeDiffPresenterTest >> testExpandingAnAncestorKeepsTheCollapsedNodeCollapsed [

	self announce: parent expanded: false.
	self announce: root expanded: true.

	self deny: (expandedNodes includes: parent)
]

{ #category : 'tests' }
RiTreeDiffPresenterTest >> testRefreshesTheCanvasOnlyWhenTheExpandedNodesChange [

	self announce: root expanded: true.
	self assert: refreshCount equals: 0.

	self announce: parent expanded: false.
	self assert: refreshCount equals: 1
]

{ #category : 'tests' }
RiTreeDiffPresenterTest >> testUncheckAlsoUnchecksTheChildren [

	presenter doUncheck: parent.

	self assertCollection: presenter shadowedIceNodes hasSameElements: {
		parent.
		child }
]
