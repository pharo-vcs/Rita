"
I check that the canvas of `RiTorchDiffPresenter` keeps the shadows of the unchecked nodes when it is drawn again and when its shapes move.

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

{ #category : 'running' }
RiTorchDiffPresenterTest >> setUp [

	| root diff |
	super setUp.
	root := RiceNode value: (RiceNoModification definition: RiceRootDefinition new).
	packageNode := root addChild: (RiceNoModification definition: (RicePackageDefinition named: 'Foo')).
	otherPackageNode := root addChild: (RiceNoModification definition: (RicePackageDefinition named: 'Bar')).
	diff := RiceDiff basicNew
		        instVarNamed: #tree put: root;
		        yourself.
	presenter := RiTorchDiffPresenter newApplication: RiSpApplication new.
	presenter model: (Dictionary new
		 at: #root put: RiRootModel new;
		 at: #iceDiff put: diff;
		 at: #diffQuery put: (RiDiffQuery new
			  diff: diff;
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
RiTorchDiffPresenterTest >> testDrawingAgainKeepsTheShadows [

	presenter shadowIceNodes: { packageNode }.

	self drawCanvas.

	self assertCollection: self shadows keys hasSameElements: { packageNode }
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
