"
I check what `RiFullDiffPresenter` gives to its canvas and its tree, which must show the same nodes.

The presenter is not built, so no canvas is drawn. The diff has one package without contents.

## Variables

### Instance variables

- **presenter** (`RiFullDiffPresenter`): the presenter under test.
- **packageNode** (`RiceNode`): the node of the only package.
- **expandedNodes** (`IdentitySet of RiceNode`): the nodes unfolded at first.
- **rootModel** (`RiRootModel`): the model shared by all the diffs.
"
Class {
	#name : 'RiFullDiffPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter',
		'packageNode',
		'expandedNodes',
		'rootModel'
	],
	#category : 'Rita-UI-Tests-Spec2-Diff',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Diff'
}

{ #category : 'helpers' }
RiFullDiffPresenterTest >> canvasPresenter [

	^ presenter instVarNamed: 'torchDiffPresenter'
]

{ #category : 'running' }
RiFullDiffPresenterTest >> setUp [

	| root |
	super setUp.
	root := RiceNode value: (RiceNoModification definition: RiceRootDefinition new).
	packageNode := root addChild: (RiceNoModification definition: (RicePackageDefinition named: 'Foo')).
	expandedNodes := IdentitySet withAll: {
		                 root.
		                 packageNode }.
	rootModel := RiRootModel new.
	presenter := RiFullDiffPresenter newApplication: RiSpApplication new.
	presenter
		rootModel: rootModel;
		expandedIceNodes: expandedNodes;
		model: (RiceDiff basicNew
			 instVarNamed: #tree put: root;
			 yourself)
]

{ #category : 'tests' }
RiFullDiffPresenterTest >> testCanvasAndTreeShareTheExpandedNodes [

	self assert: self treePresenter expandedIceNodes identicalTo: expandedNodes.
	self assert: (self canvasPresenter instVarNamed: 'expandedIceNodes') identicalTo: expandedNodes
]

{ #category : 'tests' }
RiFullDiffPresenterTest >> testCanvasAndTreeShareTheQuery [

	self assert: self canvasPresenter model identicalTo: self treePresenter model.
	self assert: self treePresenter model diff identicalTo: presenter model
]

{ #category : 'tests' }
RiFullDiffPresenterTest >> testCanvasGetsTheRootModel [

	self assert: self canvasPresenter rootModel identicalTo: rootModel
]

{ #category : 'tests' }
RiFullDiffPresenterTest >> testUncheckedNodesAreShadowedOnTheCanvas [

	self treePresenter doUncheck: packageNode.

	self assertCollection: (self canvasPresenter instVarNamed: 'shadowedIceNodes') hasSameElements: { packageNode }
]

{ #category : 'helpers' }
RiFullDiffPresenterTest >> treePresenter [

	^ presenter instVarNamed: 'treeDiffPresenter'
]
