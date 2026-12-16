"
I check that the canvas of `RiTorchDiffPresenter` keeps the outline of the selected node and the shadows of the unchecked nodes when it is drawn again and when its shapes move.

The presenter is not built: `#drawCanvas` runs its script on a new canvas, as Spec does at each refresh. The diff has two folded packages without contents.

## Variables

### Instance variables

- **presenter** (`RiTorchDiffPresenter`): the presenter under test.
- **packageNode** (`RiceNode`): the package the tests uncheck.
- **otherPackageNode** (`RiceNode`): a package that stays checked.
"
Class {
	#name : 'RiTorchDiffPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter',
		'packageNode',
		'otherPackageNode'
	],
	#category : 'Rita-UI-Tests-Spec2-Diff',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Diff'
}

{ #category : 'helpers' }
RiTorchDiffPresenterTest >> drawCanvas [

	(presenter instVarNamed: 'roassalPresenter') script value: RSCanvas new
]

{ #category : 'helpers' }
RiTorchDiffPresenterTest >> selectionOutline [

	^ (presenter instVarNamed: 'highlighingController') instVarNamed: 'primaryOutline'
]

{ #category : 'running' }
RiTorchDiffPresenterTest >> setUp [

	| root |
	super setUp.
	root := RiceNode value: (RiceNoModification definition: RiceRootDefinition new).
	packageNode := root addChild: (RiceNoModification definition: (RicePackageDefinition named: 'Foo')).
	otherPackageNode := root addChild: (RiceNoModification definition: (RicePackageDefinition named: 'Bar')).
	presenter := RiTorchDiffPresenter newApplication: RiSpApplication new.
	presenter model: (RiDiffQuery new
		 diff: (RiceDiff basicNew
			  instVarNamed: #tree put: root;
			  yourself);
		 yourself).
	self drawCanvas
]

{ #category : 'helpers' }
RiTorchDiffPresenterTest >> shadows [
	"Answer the shadow of each shadowed node."

	^ (presenter instVarNamed: 'highlighingController') instVarNamed: 'shadowByIceNode'
]

{ #category : 'helpers' }
RiTorchDiffPresenterTest >> shapeOf: aNode [

	^ ((presenter instVarNamed: 'highlighingController') instVarNamed: 'shapeByModel') at: aNode
]

{ #category : 'tests' }
RiTorchDiffPresenterTest >> testDrawingAgainAfterUnselectingOutlinesNothing [

	presenter selectIceNode: packageNode.
	presenter selectIceNode: nil.

	self drawCanvas.

	self assert: self selectionOutline isNil
]

{ #category : 'tests' }
RiTorchDiffPresenterTest >> testDrawingAgainKeepsTheSelection [

	presenter selectIceNode: packageNode.

	self drawCanvas.

	self assert: self selectionOutline model identicalTo: (self shapeOf: packageNode)
]

{ #category : 'tests' }
RiTorchDiffPresenterTest >> testDrawingAgainKeepsTheShadows [

	presenter shadowIceNodes: { packageNode }.

	self drawCanvas.

	self assertCollection: self shadows keys hasSameElements: { packageNode }
]

{ #category : 'tests' }
RiTorchDiffPresenterTest >> testRightClickAsksTheMenuOfTheNode [

	| requestedNode |
	presenter whenNodeMenuRequestedDo: [ :node | requestedNode := node ].
	self drawCanvas.

	(self shapeOf: packageNode) announce: (RSMouseRightClick new
		 shape: (self shapeOf: packageNode);
		 yourself).

	self assert: requestedNode identicalTo: packageNode
]

{ #category : 'tests' }
RiTorchDiffPresenterTest >> testShadowFollowsItsShape [

	presenter shadowIceNodes: { packageNode }.

	(self shapeOf: packageNode) translateBy: 100 @ 50.

	self assert: (self shadows at: packageNode) position equals: (self shapeOf: packageNode) position
]

{ #category : 'tests' }
RiTorchDiffPresenterTest >> testShadowIceNodesReplacesTheShadows [

	presenter shadowIceNodes: { packageNode }.
	presenter shadowIceNodes: { otherPackageNode }.

	self assertCollection: self shadows keys hasSameElements: { otherPackageNode }
]

{ #category : 'tests' }
RiTorchDiffPresenterTest >> testShadowsGivenBeforeTheCanvasIsDrawn [

	presenter instVarNamed: 'highlighingController' put: nil.
	presenter shadowIceNodes: { packageNode }.

	self drawCanvas.

	self assertCollection: self shadows keys hasSameElements: { packageNode }
]
