"
I am the tree of the changes of a diff, next to its canvas in `RiFullDiffPresenter`. I decide which nodes are unfolded and which are unchecked, and the canvas follows: it draws an unfolded node with its contents, and a shadow over an unchecked one.

My model is the `RiDiffQuery` I share with the canvas. The nodes unfolded at first come from `#expandedIceNodes:`, sent before `#model:`. I then update this set in place, because the canvas reads the same one.

## Implementation Notes

Highlighting the rows of the nodes hovered on the canvas bypasses the public API of FastTable on purpose: the public one scrolls to the highlighted row, and the tree would move under the mouse. It is also deferred, to not refresh the table for each shape the mouse crosses.

## Variables

### Instance variables

- **treeTable** (`SpTreeTablePresenter`): the tree, with a checkbox for each node.
- **expandedIceNodes** (`IdentitySet of RiceNode`): the unfolded nodes, shared with the canvas.
- **shadowedIceNodes** (`IdentitySet of RiceNode`): the unchecked nodes.
- **highlightDeferrer** (`OmDeferrer`): delays the highlight of the hovered nodes.
- **iceNodeCollectionToHighlight** (`Collection of RiceNode`): the nodes to highlight next, empty to remove the highlight.
- **checkedSelectionUpdateBlock** (`BlockClosure`): evaluated when the user checks or unchecks a node.
- **nodesHighlightedBlock** (`BlockClosure`): evaluated with the hovered nodes, empty when the mouse leaves them.
- **expandedIceNodesChangedBlock** (`BlockClosure`): evaluated when nodes were folded or unfolded.
"
Class {
	#name : 'RiTreeDiffPresenter',
	#superclass : 'RiPresenter',
	#instVars : [
		'treeTable',
		'highlightDeferrer',
		'iceNodeCollectionToHighlight',
		'checkedSelectionUpdateBlock',
		'nodesHighlightedBlock',
		'expandedIceNodesChangedBlock',
		'expandedIceNodes',
		'shadowedIceNodes'
	],
	#category : 'Rita-UI-Spec-Diff',
	#package : 'Rita-UI',
	#tag : 'Spec-Diff'
}

{ #category : 'private' }
RiTreeDiffPresenter >> actOnSelectionChange [

	checkedSelectionUpdateBlock value.
	
	"We refresh the table to propagate changes to children"
	treeTable refresh
]

{ #category : 'initialization' }
RiTreeDiffPresenter >> contextMenuForTable [

	| menu selected |
	menu := self newMenu.

	selected := treeTable selection selectedItem.

	menu addItem: [ :item |
		item
			name: 'Browse in the image';
			icon: (self iconNamed: #smallSystemBrowser);
			enabled: (selected isNotNil and: [ selected value canBeBrowsed ]);
			action: [ selected value browse ] ].
	menu addItem: [ :item |
		item
			name: 'Expand with all children';
			action: [ self doExpandWithAllChildren ] ].
	menu addItem: [ :item |
		item
			name: 'Collapse with all children';
			action: [ self doCollapseWithAllChildren ] ].
	menu addItem: [ :item |
		item
			name: 'Inspect object';
			icon: (self iconNamed: #smallInspectIt);
			action: [ selected inspect ] ].

	^ menu
]

{ #category : 'layout' }
RiTreeDiffPresenter >> defaultLayout [

	^ SpBoxLayout newHorizontal
		  add: #treeTable;
		  yourself
]

{ #category : 'check/uncheck' }
RiTreeDiffPresenter >> doCheck: anIceNode [

	self shadowedIceNodes
		removeAllFoundIn: anIceNode allChildren;
		removeAllFoundIn: anIceNode withAllParentNodes.

	self actOnSelectionChange
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> doCollapseOneLevel [
	self doValueOnSelectedFastTableItemToExpandOrCollapse: [ :fastTableItem | 
		(fastTableItem hasChildren and: [ fastTableItem isExpanded ]) 
			ifTrue: [ fastTableItem collapse ]
			ifFalse: [ 
				| path |
				path := treeTable selection selectedPath.
				path size >= 2 ifTrue: [
					treeTable
						selectPath: path allButLast
						scrollToSelection: true ] ] ]
]

{ #category : 'expanding-collapsing' }
RiTreeDiffPresenter >> doCollapseWithAllChildren [
	self
		doValueOnSelectedFastTableItemToExpandOrCollapse: [ :fastTableItem | 
			treeTable unselectAll. "This seems to avoid a random error"
			fastTableItem
				collapseAll";
				refreshTable" ]
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> doExpandOneLevel [
	self
		doValueOnSelectedFastTableItemToExpandOrCollapse: [ :fastTableItem | fastTableItem expand ]
]

{ #category : 'collapse/expand' }
RiTreeDiffPresenter >> doExpandWithAllChildren [
	self
		doValueOnSelectedFastTableItemToExpandOrCollapse: [ :fastTableItem | 
			treeTable unselectAll. "This seems to avoid a random error"
			fastTableItem
				expandAll";
				refreshTable" ]
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> doInitialTreeExpansion [
	"We expand the nodes we saved as expanded in a single pass: the tree refreshes and notifies #whenExpandChangedDo: handlers only once. The index path of a node is computed from its parents, and the children of each parent are read once: searching the tree for each node is quadratic. Nodes that are not shown in the tree (the root, or a node whose ancestor is not shown) are ignored."

	| paths childrenByParent |
	paths := OrderedCollection new.
	childrenByParent := IdentityDictionary new.
	self expandedIceNodes do: [ :each |
			each hasParent ifTrue: [
					| indexPath |
					indexPath := each withAllParentNodes collect: [ :node | (childrenByParent at: node parent ifAbsentPut: [ node parent children asArray ]) identityIndexOf: node ].
					(indexPath includes: 0) ifFalse: [ paths add: indexPath ] ] ].
	treeTable expandPaths: paths
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> doToggleExpandOneLevel [

	self doValueOnSelectedFastTableItemToExpandOrCollapse: [ :fastTableItem | fastTableItem isExpanded ifTrue: [ fastTableItem collapse ] ifFalse: [ fastTableItem expand ] ]
]

{ #category : 'check/uncheck' }
RiTreeDiffPresenter >> doUncheck: anIceNode [

	self shadowedIceNodes
		add: anIceNode;
		addAll: anIceNode allChildren.

	self actOnSelectionChange
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> doValueOnSelectedFastTableItemToExpandOrCollapse: aBlock [
	| fastTableItem |
	fastTableItem := treeTable adapter widget dataSource
		itemAtPath: treeTable selection selectedPath.

	aBlock value: fastTableItem
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> expandedIceNodes [

	^ expandedIceNodes
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> expandedIceNodes: anIdentitySet [
	"Set the nodes unfolded at first. Send me before #model:. I update this set when the user folds or unfolds nodes, and the canvas reads the same one."

	expandedIceNodes := anIdentitySet
]

{ #category : 'highlighting' }
RiTreeDiffPresenter >> hackFastTableForSecondaryHighligthing: table [

	table beRitaContainer.
	table container
		blockForMouseEnter: [ :rowIndex | nodesHighlightedBlock value: { (table dataSource realElementAt: rowIndex) } ];
		blockForMouseLeave: [ :rowIndex | nodesHighlightedBlock value: #(  ) ]
]

{ #category : 'highlighting' }
RiTreeDiffPresenter >> highlightIceNode: iceNodeCollection [
	iceNodeCollectionToHighlight := iceNodeCollection.
	highlightDeferrer schedule.
]

{ #category : 'initialization' }
RiTreeDiffPresenter >> initialize [

	super initialize.

	highlightDeferrer := OmDeferrer send: #refreshHighlight to: self after: 100 milliSeconds.

	"Identity sets because they are searched a lot, and comparing two nodes with #= compares their children too."
	expandedIceNodes := IdentitySet new.
	shadowedIceNodes := IdentitySet new.

	"Do nothing until someone subscribes with the when...Do: methods."
	nodesHighlightedBlock := [ :iceNodes |  ].
	expandedIceNodesChangedBlock := [ ].
	checkedSelectionUpdateBlock := [ ]
]

{ #category : 'initialization' }
RiTreeDiffPresenter >> initializePresenters [

	treeTable := self newTreeTable.
	treeTable
		children: [ :each | each children ];
		contextMenu: [ self contextMenuForTable ];
		addColumn: (SpCompositeTableColumn withAll: {
			 (SpCheckBoxTableColumn new
				  evaluated: [ :iceNode | self isChecked: iceNode ];
				  onActivation: [ :iceNode | self doCheck: iceNode ];
				  onDeactivation: [ :iceNode | self doUncheck: iceNode ];
				  width: 20;
				  yourself).
			 (SpImageTableColumn evaluated: [ :each | each value icon ]).
			 (SpStringTableColumn evaluated: [ :each | ' ' , each value definition ritaAsTextForTree0 ]).
			 (SpStringTableColumn evaluated: [ :each |
				  (' ·  ' , each value definition ritaAsTextForTree1 , (each value moveDescription ifNotEmpty: [ :description | ' · ' , description ])) asText
					  addAttribute: (TextFontReference toFont: StandardFonts balloonFont);
					  makeAllColor: self aesthetics secondaryTextColor;
					  yourself ]) });
		whenExpandChangedDo: [ :announcement | self updateExpandedIceNodesFrom: announcement ].

	treeTable
		bindKeyCombination: Character space toAction: [ self toggleSelection ];
		bindKeyCombination: Character arrowLeft toAction: [ self doCollapseOneLevel ];
		bindKeyCombination: Character arrowRight toAction: [ self doExpandOneLevel ].

	treeTable whenBuiltDo: [ :ann | "Note: All items are already instantiated at this point"
		self hackFastTableForSecondaryHighligthing: ann widget.
		self doInitialTreeExpansion ]
]

{ #category : 'check/uncheck' }
RiTreeDiffPresenter >> isChecked: anIceNode [
	^ (self shadowedIceNodes includes: anIceNode) not
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> refreshExpand [

	self flag: #todo. "Try to avoid race conditions..."
	highlightDeferrer flush.
	expandedIceNodesChangedBlock value
]

{ #category : 'highlighting' }
RiTreeDiffPresenter >> refreshHighlight [
	| table indices |
	table := treeTable adapter widget.

	indices := iceNodeCollectionToHighlight collect: [ :each |
		table dataSource indexOfElement: each  ].

	table highlightedIndexes = indices ifTrue: [ ^self ].
	
	(table highlightedIndexes isEmpty and: [ 
		indices noneSatisfy: [ :each | table isIndexVisible: each ] ])
			ifTrue: [ ^self ].

	"Do #highlightIndexes: but without auto-scrolling."
	self defer: [
		table
			basicHighlightIndexes: indices;
			refresh ]
]

{ #category : 'check/uncheck' }
RiTreeDiffPresenter >> refreshOnCheckedIceNodesChanged [
	self defer: [ treeTable adapter widget refresh ]
]

{ #category : 'updating' }
RiTreeDiffPresenter >> refreshOnModelUpdate [

	treeTable roots: model treeToQuery children
]

{ #category : 'highlighting' }
RiTreeDiffPresenter >> selectIceNode: anIceNode [
	treeTable selectedItem = anIceNode
		ifTrue: [ ^ self ].
	treeTable
		selectPath: (treeTable selection pathOf: anIceNode)
		scrollToSelection: true
]

{ #category : 'accessing' }
RiTreeDiffPresenter >> selectedIceNode [
	^ treeTable selectedItem
]

{ #category : 'check/uncheck' }
RiTreeDiffPresenter >> shadowedIceNodes [
	"Answer the unchecked nodes."

	^ shadowedIceNodes
]

{ #category : 'check/uncheck' }
RiTreeDiffPresenter >> toggleSelection [
	| anIceNode |
	anIceNode := treeTable selection selectedItem.
	anIceNode ifNil: [ ^self ].
	(self isChecked: anIceNode)
		ifTrue: [ self doUncheck: anIceNode ]
		ifFalse: [ self doCheck: anIceNode ]
]

{ #category : 'expand/collapse' }
RiTreeDiffPresenter >> updateExpandedIceNodesFrom: anExpansionAnnouncement [
	"The tree announces the expansion or collapse of each of its items, also for the children of an item expanded or collapsed with all its children, and for the ancestors of a newly selected item.
	I therefore update only the announced items: updating their children too would reopen the children collapsed on their own whenever an ancestor is announced."

	| oldSize |
	oldSize := self expandedIceNodes size.
	anExpansionAnnouncement items do: [ :item | anExpansionAnnouncement expanded ifTrue: [ self expandedIceNodes add: item ] ifFalse: [ self expandedIceNodes remove: item ifAbsent: [ ] ] ].
	oldSize = self expandedIceNodes size ifFalse: [ self refreshExpand ]
]

{ #category : 'enumerating' }
RiTreeDiffPresenter >> whenCheckedSelectionChangedDo: aBlock [
	"I save an action to execute when the use click the checkboxes of the tree."

	checkedSelectionUpdateBlock := aBlock
]

{ #category : 'enumerating' }
RiTreeDiffPresenter >> whenExpandedIceNodesChangedDo: aBlock [
	"aBlock is evaluated when the user folds or unfolds nodes, after I updated #expandedIceNodes."

	expandedIceNodesChangedBlock := aBlock
]

{ #category : 'enumerating' }
RiTreeDiffPresenter >> whenNodeSelectedDo: aBlock [
	"aBlock receives the selected node, or nil when the selection is empty."

	treeTable whenSelectionChangedDo: [ :selection | aBlock value: selection selectedItem ]
]

{ #category : 'enumerating' }
RiTreeDiffPresenter >> whenNodesHighlightedDo: aBlock [
	"aBlock receives a collection with the hovered node, empty when the mouse leaves it."

	nodesHighlightedBlock := aBlock
]
