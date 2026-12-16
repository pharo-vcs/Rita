"
I am the canvas of a diff, next to its tree in `RiFullDiffPresenter`, with a toolbar to refresh, fold, unfold, zoom and open the settings of Rita (`RiSettings`).

Each unfolded package is a rectangle around its classes, traits and method extensions, in which subclasses are drawn under their superclass when it is in the same package. Each folded package is a small titled box, and the plain files share one box. The canvas then packs these shapes to fill its width.

`RiTorchRenderer` builds the shapes, and `RiHighlightingController` draws on them what the tree selects, hovers or unchecks. My model is the `RiDiffQuery` I share with the tree. `RiFullDiffPresenter>>#refreshOnModelUpdate` also gives me the unfolded nodes of the tree with `#expandedIceNodes:`. This presenter subscribes with my `when...Do:` methods to what the user does on the shapes and the toolbar: I never fold or unfold a node myself.

Instance variables:
- roassalPresenter: the presenter of the canvas, which rebuilds it on refresh.
- toolBar: the toolbar above the canvas.
- highlighingController: the controller of the outlines, shadows and move arrows of the current canvas.
- canvas: the current canvas.
- renderer: the builder of the shapes of the current canvas.
- rootModel: the `RiRootModel` that keeps the choices shared by all the diffs: whether to show the hierarchies and the legend.
- expandedIceNodes: the nodes to draw unfolded, the same set as the one the tree updates.
- shadowedIceNodes: the nodes unchecked in the tree, to shadow each time the canvas is drawn.
- selectedIceNode: the selected node, or nil, to outline each time the canvas is drawn.
- previousExpandedIceNodes: the nodes unfolded when the canvas was last built, to outline what was just folded or unfolded.
- nodeSelectedBlock: the block to evaluate with the node of a clicked shape.
- nodesHighlightedBlock: the block to evaluate with the hovered nodes.
- nodeExpandToggledBlock: the block to evaluate with the node of a double-clicked shape.
- nodeMenuRequestedBlock: the block to evaluate with the node of a right-clicked shape.
- expandAllBlock: the block to evaluate to unfold all the nodes.
- collapseAllBlock: the block to evaluate to fold all the nodes.
"
Class {
	#name : 'RiTorchDiffPresenter',
	#superclass : 'RiPresenter',
	#instVars : [
		'roassalPresenter',
		'toolBar',
		'highlighingController',
		'canvas',
		'renderer',
		'expandedIceNodes',
		'nodeSelectedBlock',
		'nodesHighlightedBlock',
		'nodeExpandToggledBlock',
		'expandAllBlock',
		'collapseAllBlock',
		'previousExpandedIceNodes',
		'shadowedIceNodes',
		'rootModel',
		'selectedIceNode',
		'nodeMenuRequestedBlock'
	],
	#category : 'Rita-UI-Spec-Diff',
	#package : 'Rita-UI',
	#tag : 'Spec-Diff'
}

{ #category : 'canvas building' }
RiTorchDiffPresenter >> buildCanvas [

	canvas color: self aesthetics backgroundColor.

	highlighingController := RiHighlightingController canvas: canvas aesthetics: self aesthetics.
	renderer := self newRenderer.

	self buildClassesTraitsExtensionsAndConnections.
	self buildFileStructureAndConnections.

	self canvasLayout on: canvas nodes.

	canvas
		addInteraction: self zoomingInteraction;
		addInteraction: self packInteraction;
		when: RSMouseClick do: [ self selectIceNode: nil ] for: self.

	self buildHelpIcon.
	self buildLegend.

	self highlightChildrenOfExpandedNodes.
	highlighingController
		setPrimaryOutlineTo: selectedIceNode;
		setShadowedIceNodes: shadowedIceNodes
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> buildClassesTraitsExtensionsAndConnections [
	"Draw each unfolded package as a rectangle around its classes, traits and method extensions, and each folded package as a titled box."

	| iceNodes drawnPackageIceNodes |
	iceNodes := model nodesForBehaviors , model nodesForMethodExtensions select: [ :each | renderer areAllParentsExpanded: each ].
	drawnPackageIceNodes := IdentitySet new.
	model nodesForPackages do: [ :packageIceNode |
		(renderer isExpanded: packageIceNode)
			ifTrue: [
				(renderer areAllParentsExpanded: packageIceNode) ifTrue: [
					drawnPackageIceNodes add: packageIceNode.
					canvas add: (self shapeForPackage: packageIceNode containing: (iceNodes select: [ :each | each parent == packageIceNode ])) ] ]
			ifFalse: [ canvas add: (renderer shapeForPackage: packageIceNode) ] ].

	"Classes outside a package, if any, are drawn on their own"
	canvas addAll: (iceNodes reject: [ :each | drawnPackageIceNodes includes: each parent ] thenCollect: [ :each | renderer shapeFor: each ])
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> buildFileStructureAndConnections [

	| iceNodes |
	iceNodes := model nodesForFiles select: [ :each | renderer areAllParentsExpanded: each ].

	iceNodes ifNotEmpty: [ canvas add: (renderer shapeForFilesBox: iceNodes) ]
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> buildHelpIcon [

	self flag: #todo. "Hacky: Update help icon"
	(canvas fixedShapes detect: [ :each | each class = RSLabel ])
		text: '?'";
		fontSize: 10."
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> buildLegend [

	(RiLegend aesthetics: self aesthetics)
		isExpanded: self rootModel showLegend;
		whenToggledDo: [ :isExpanded | self rootModel showLegend: isExpanded ];
		renderIn: canvas
]

{ #category : 'accessing' }
RiTorchDiffPresenter >> canvas [
	^ canvas
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> canvasLayout [
	^ RSTreeLayout new
		verticalGap: self aesthetics gapFromClassToSubclass;
		horizontalGap: self aesthetics gapFromSubclassToSibling;
		yourself
]

{ #category : 'layout' }
RiTorchDiffPresenter >> defaultLayout [

	^ SpBoxLayout newVertical
		  add: toolBar expand: false;
		  add: roassalPresenter;
		  yourself
]

{ #category : 'accessing' }
RiTorchDiffPresenter >> ensureAddShadowLayerOverAll: iceNodeCollection [
	highlighingController ifNil: [ ^ self ].
	highlighingController ensureAddShadowLayerOverAll: iceNodeCollection

]

{ #category : 'accessing' }
RiTorchDiffPresenter >> ensureRemoveShadowLayerFromAll: iceNodeCollection [
	highlighingController ifNil: [ ^ self ].
	highlighingController ensureRemoveShadowLayerFromAll: iceNodeCollection

]

{ #category : 'accessing' }
RiTorchDiffPresenter >> expandedIceNodes: anIdentitySet [
	"Set the nodes to draw unfolded: the set that the tree updates. Send me before #model:."

	expandedIceNodes := anIdentitySet
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> hierarchyLinesBetween: classShapes [
	"Answer a line from each shape of classShapes to the shape of its superclass, when it is one of classShapes."

	| edgeBuilder |
	edgeBuilder := renderer defaultEdgeBuilder.
	^ classShapes
		  collect: [ :shape |
			  (self superclassNameOf: shape model) ifNotNil: [ :superclassName |
				  classShapes detect: [ :each | each model value definition name = superclassName ] ifFound: [ :superclassShape | edgeBuilder edgeFrom: superclassShape to: shape ] ifNone: [ nil ] ] ]
		  thenSelect: [ :each | each isNotNil ]
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> hierarchyOf: aShape lines: lines [
	"Answer aShape and the shapes of its subclasses, in a group."

	| group |
	group := RSGroup with: aShape.
	lines select: [ :line | line from == aShape ] thenDo: [ :line | group addAll: (self hierarchyOf: line to lines: lines) ].
	^ group
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> highlightChildrenOfExpandedNodes [
	"Outline for a moment the nodes folded or unfolded since the canvas was last built."

	| lastExpandedIceNodes newIceNodes |
	lastExpandedIceNodes := previousExpandedIceNodes.
	previousExpandedIceNodes := expandedIceNodes copy.

	"First time, escape."
	lastExpandedIceNodes ifNil: [ ^ self ].

	"The expanded nodes, then the collapsed ones"
	newIceNodes := Set new
		               addAll: (expandedIceNodes difference: lastExpandedIceNodes);
		               addAll: (lastExpandedIceNodes difference: expandedIceNodes);
		               yourself.

	"Unfolding a package draws its classes inside it"
	newIceNodes addAll: (newIceNodes flatCollect: #children).

	highlighingController setTempraryOutlineToAll: (highlighingController shapesOf: newIceNodes)
]

{ #category : 'accessing' }
RiTorchDiffPresenter >> highlightIceNode: iceNodeCollection [
	highlighingController ifNil: [ ^ self ].
	highlighingController setSecondaryOutlineToAll: iceNodeCollection.

]

{ #category : 'initialization' }
RiTorchDiffPresenter >> initialize [

	super initialize.

	rootModel := RiRootModel new.
	expandedIceNodes := IdentitySet new.
	shadowedIceNodes := IdentitySet new.

	"Do nothing until someone subscribes with the when...Do: methods."
	nodeSelectedBlock := [ :iceNode |  ].
	nodesHighlightedBlock := [ :iceNodes |  ].
	nodeExpandToggledBlock := [ :iceNode |  ].
	nodeMenuRequestedBlock := [ :iceNode |  ].
	expandAllBlock := [ ].
	collapseAllBlock := [ ]
]

{ #category : 'initialization' }
RiTorchDiffPresenter >> initializePresenters [

	toolBar := self newSettingsToolBar.
	roassalPresenter := self newRoassalPresenter.
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> newRenderer [

	^ (RiTorchRenderer rootModel: rootModel aesthetics: self aesthetics highlighingController: highlighingController)
		  expandedIceNodes: expandedIceNodes;
		  whenNodeSelectedDo: nodeSelectedBlock;
		  whenNodesHighlightedDo: nodesHighlightedBlock;
		  whenNodeExpandToggledDo: nodeExpandToggledBlock;
		  whenNodeMenuRequestedDo: nodeMenuRequestedBlock;
		  yourself
]

{ #category : 'initialization' }
RiTorchDiffPresenter >> newRoassalPresenter [
	^ (self instantiate: SpRoassalPresenter)
		script: [ :newCanvas | 
			model ifNotNil: [
				canvas := newCanvas.
				self buildCanvas ] ];
		yourself
]

{ #category : 'initialization' }
RiTorchDiffPresenter >> newRootModelToggleButtonFor: aSymbol label: label icon: iconSymbol help: help [

	^ (self instantiate: SpToolbarToggleButtonPresenter)
		label: label;
		help: help;
		icon: (self iconNamed: iconSymbol);
		action: [ 
			self rootModel toggle: aSymbol.
			self refreshOnModelUpdate ];
		yourself
]

{ #category : 'initialization' }
RiTorchDiffPresenter >> newSettingsToolBar [

	| settingsButton connectHierarchiesButton zoomToFitButton zoomInButton zoomOutButton expandAllButton refreshButton collapseAllButton |
	connectHierarchiesButton := self
		                            newRootModelToggleButtonFor: #connectHierarchies
		                            label: 'Hierarchy'
		                            icon: #hierarchy
		                            help: 'Whether connect subclasses or leave them free.'.
	zoomToFitButton := (self instantiate: SpToolbarButtonPresenter)
		                   label: 'Fit Zoom';
		                   icon: (self iconNamed: #glamorousZoomToFit);
		                   help: 'Zoom canvas to fit camera on all visual objects.';
		                   action: [ RSZoomToFitCanvasInteraction new animatedZoomToFit: canvas ];
		                   yourself.
	zoomInButton := (self instantiate: SpToolbarButtonPresenter)
		                label: 'Zoom in';
		                icon: (self iconNamed: #glamorousZoomIn);
		                help: 'Increase zoom (in canvas).';
		                action: [ RSKeyNavigationCanvasInteraction new zoomIn: canvas ];
		                yourself.
	zoomOutButton := (self instantiate: SpToolbarButtonPresenter)
		                 label: 'Zoom out';
		                 icon: (self iconNamed: #glamorousZoomOut);
		                 help: 'Decrease zoom (in canvas).';
		                 action: [ RSKeyNavigationCanvasInteraction new zoomOut: canvas ];
		                 yourself.

	collapseAllButton := (self instantiate: SpToolbarButtonPresenter)
		                     label: 'Collapse All';
		                     icon: (self iconNamed: #haloDup);
		                     help: 'Collapse all visual objects.';
		                     action: [ collapseAllBlock value ];
		                     yourself.
	expandAllButton := (self instantiate: SpToolbarButtonPresenter)
		                   label: 'Expand All';
		                   icon: (self iconNamed: #haloDrag);
		                   help: 'Expand all visual objects.';
		                   action: [ expandAllBlock value ];
		                   yourself.

	refreshButton := (self instantiate: SpToolbarButtonPresenter)
		                 label: 'Refresh';
		                 icon: (self iconNamed: #glamorousRefresh);
		                 help: 'Redraw the canvas.';
		                 action: [
			                 roassalPresenter refresh.
			                 canvas morph resumeAfterDrawError ];
		                 yourself.


	settingsButton := (self instantiate: SpToolbarButtonPresenter)
		                  label: 'Settings';
		                  icon: (self iconNamed: #configuration);
		                  help: 'Open the settings of Rita, such as the unchanged classes to show.';
		                  action: [ self openSettings ];
		                  yourself.

	^ self newToolbar
		  addItem: refreshButton;
		  addItem: expandAllButton;
		  addItem: collapseAllButton;
		  addItem: connectHierarchiesButton;
		  addItem: settingsButton;
		  addItemRight: zoomInButton;
		  addItemRight: zoomOutButton;
		  addItemRight: zoomToFitButton;
		  yourself
]

{ #category : 'actions' }
RiTorchDiffPresenter >> openSettings [
	"Open the settings browser on the group of Rita, whose changes build the diffs again."

	StSettingsBrowser open presenter selectPath: #( #tools #rita )
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> packHierarchiesOf: shapes lines: lines [
	"Draw each hierarchy of shapes as a tree, subclasses under their superclass, and the classes without hierarchy in rows, as one block. Then lay out the trees and this block in rows, the tallest first, no wider than #packingWidthFor: answers, so that a package is about as wide as it is high."

	| connected treeLayout blocks lone width gap |
	gap := self aesthetics gapBetweenClassesOfPackage.
	connected := shapes select: [ :shape | lines anySatisfy: [ :line | line from == shape or: [ line to == shape ] ] ].
	treeLayout := self canvasLayout
		              edges: lines;
		              yourself.
	treeLayout on: connected.
	blocks := (treeLayout rootNodesFor: connected) collect: [ :root | self hierarchyOf: root lines: lines ] as: OrderedCollection.
	lone := shapes reject: [ :shape | connected includes: shape ].
	width := self packingWidthFor: blocks , lone.
	lone ifNotEmpty: [
		RSFlowLayout new
			maxWidth: width;
			gapSize: gap;
			on: (lone asSortedCollection: [ :a :b | a height >= b height ]).
		blocks add: (RSGroup withAll: lone) ].
	RSFlowLayout new
		maxWidth: width;
		gapSize: gap;
		on: (blocks asSortedCollection: [ :a :b | a encompassingRectangle height >= b encompassingRectangle height ]).
	lines do: [ :line | line update ]
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> packInteraction [
	"Interaction to pack hierarachies."

	| packer |
	packer := RSHierarchyPackerInteraction new.
	packer rectanglePackLayout gap: self aesthetics gapBetweenHierarchies.
	^ packer

]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> packingWidthFor: blocks [
	"Answer the width of the rows of a package: that of a rectangle half again as wide as it is high holding the area of blocks, but no less than the widest of them."

	| gap area |
	gap := self aesthetics gapBetweenClassesOfPackage.
	area := blocks inject: 0 into: [ :sum :each |
		        | blockExtent |
		        blockExtent := each encompassingRectangle extent + gap.
		        sum + (blockExtent x * blockExtent y) ].
	^ (area * 1.5) sqrt max: (blocks inject: 0 into: [ :widest :each | widest max: each encompassingRectangle width ])
]

{ #category : 'updating' }
RiTorchDiffPresenter >> refreshOnModelUpdate [

	roassalPresenter refresh
]

{ #category : 'accessing' }
RiTorchDiffPresenter >> rootModel [

	^ rootModel
]

{ #category : 'accessing' }
RiTorchDiffPresenter >> rootModel: aRiRootModel [
	"Set the model that keeps the choices shared by all the diffs, such as whether to show the hierarchies and the legend. Send me before #model:."

	rootModel := aRiRootModel
]

{ #category : 'accessing' }
RiTorchDiffPresenter >> selectIceNode: anIceNode [
	"Outline the shape of anIceNode and show the methods polymorphic with it, or remove both when anIceNode is nil. I keep it to outline it again each time the canvas is drawn."

	selectedIceNode := anIceNode.
	highlighingController ifNotNil: [ highlighingController setPrimaryOutlineTo: anIceNode ]
]

{ #category : 'accessing' }
RiTorchDiffPresenter >> shadowIceNodes: iceNodes [
	"Put a shadow over the shapes of iceNodes, and over no other. I keep them to shadow them again each time the canvas is drawn."

	shadowedIceNodes := iceNodes.
	highlighingController ifNotNil: [ highlighingController setShadowedIceNodes: iceNodes ]
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> shapeForPackage: packageIceNode containing: iceNodes [
	"Answer the rectangle of an unfolded package around the shapes of iceNodes, its classes, traits and extensions. Subclasses are drawn under their superclass when it is in the same package."

	| shapes lines |
	shapes := iceNodes collect: [ :each | renderer shapeForClass: each ].
	lines := self rootModel connectHierarchies ifTrue: [ self hierarchyLinesBetween: shapes ] ifFalse: [ #(  ) ].
	self packHierarchiesOf: shapes lines: lines.
	^ renderer shapeForExpandedPackage: packageIceNode shapes: shapes , lines
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> superclassNameOf: iceNode [

	^ iceNode value definition propertyDefinitions detect: [ :each | each name = #superclassName ] ifFound: [ :found | found propertyValue ] ifNone: [ nil ]
]

{ #category : 'enumerating' }
RiTorchDiffPresenter >> whenCollapseAllDo: aBlock [
	"aBlock is evaluated when the user asks to fold all the nodes."

	collapseAllBlock := aBlock
]

{ #category : 'enumerating' }
RiTorchDiffPresenter >> whenExpandAllDo: aBlock [
	"aBlock is evaluated when the user asks to unfold all the nodes."

	expandAllBlock := aBlock
]

{ #category : 'enumerating' }
RiTorchDiffPresenter >> whenNodeExpandToggledDo: aBlock [
	"aBlock receives the node of a double-clicked shape, to fold or unfold."

	nodeExpandToggledBlock := aBlock
]

{ #category : 'enumerating' }
RiTorchDiffPresenter >> whenNodeMenuRequestedDo: aBlock [
	"aBlock receives the node of a right-clicked shape, whose menu has to be opened."

	nodeMenuRequestedBlock := aBlock
]

{ #category : 'enumerating' }
RiTorchDiffPresenter >> whenNodeSelectedDo: aBlock [
	"aBlock receives the node of a clicked shape."

	nodeSelectedBlock := aBlock
]

{ #category : 'enumerating' }
RiTorchDiffPresenter >> whenNodesHighlightedDo: aBlock [
	"aBlock receives a collection with the node of the hovered shape, empty when the mouse leaves it."

	nodesHighlightedBlock := aBlock
]

{ #category : 'canvas building' }
RiTorchDiffPresenter >> zoomingInteraction [
	"Interaction for zooming."

	| anInteraction |
	anInteraction := RSCanvasController new.
	anInteraction configuration
		useBasicZoom;
		maxScale: 3.0.
	^ anInteraction

]
