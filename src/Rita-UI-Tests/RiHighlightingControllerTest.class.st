"
I check the shapes that `RiHighlightingController` changes when a method is hovered or selected: it outlines the method, and gives another border to the other methods with the same selector.

I give it a hand-made `RiceNode` tree and a plain box per drawn node, so that no window is needed. The tree has one package, and each test adds its classes and methods.

## Variables

### Instance variables

- **canvas** (`RSCanvas`): the canvas of the boxes.
- **controller** (`RiHighlightingController`): the controller under test.
- **packageNode** (`RiceNode`): the package that holds the classes.
- **shapes** (`IdentityDictionary of RiceNode to RSBox`): the box of each drawn node.
"
Class {
	#name : 'RiHighlightingControllerTest',
	#superclass : 'TestCase',
	#instVars : [
		'canvas',
		'controller',
		'packageNode',
		'shapes'
	],
	#category : 'Rita-UI-Tests-Spec2-Diff',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Diff'
}

{ #category : 'helpers' }
RiHighlightingControllerTest >> addClassNamed: aString [

	^ packageNode addChild: (RiceNoModification definition: (RiceClassDefinition named: aString))
]

{ #category : 'helpers' }
RiHighlightingControllerTest >> addMethodNamed: aString to: classNode [

	^ classNode addChild: (RiceAddition definition: (RiceMethodDefinition
		    className: classNode value name
		    classIsMeta: false
		    protocol: 'running'
		    name: aString
		    sourceCode: aString))
]

{ #category : 'helpers' }
RiHighlightingControllerTest >> draw: aNode [
	"Draw a box for aNode, as the renderer does for each node whose parents are unfolded."

	| shape |
	shape := RSBox new
		         model: aNode;
		         yourself.
	canvas add: shape.
	shape addInteraction: controller.
	shapes at: aNode put: shape
]

{ #category : 'helpers' }
RiHighlightingControllerTest >> drawMethodNamed: aString inClassNamed: className [

	| node |
	node := self addMethodNamed: aString to: (self addClassNamed: className).
	self draw: node.
	^ node
]

{ #category : 'helpers' }
RiHighlightingControllerTest >> polymorphicNodes [
	"Answer the nodes whose shape has the border of the methods polymorphic with the hovered one."

	| color |
	color := RiAestheticsModel new polymorphicBorder color.
	^ shapes keys select: [ :node | (shapes at: node) border isNotNil and: [ (shapes at: node) border color = color ] ]
]

{ #category : 'running' }
RiHighlightingControllerTest >> setUp [

	| root |
	super setUp.
	canvas := RSCanvas new.
	controller := RiHighlightingController canvas: canvas aesthetics: RiAestheticsModel new.
	shapes := IdentityDictionary new.
	root := RiceNode value: (RiceNoModification definition: RiceRootDefinition new).
	packageNode := root addChild: (RiceNoModification definition: (RicePackageDefinition named: 'Foo'))
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testFoldedClassGetsTheBorderForItsMethods [

	| setUpNode foldedClassNode |
	setUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'A').
	foldedClassNode := self addClassNamed: 'B'.
	self addMethodNamed: 'setUp' to: foldedClassNode.
	self draw: setUpNode.
	self draw: foldedClassNode.

	controller setSecondaryOutlineToAll: { setUpNode }.

	self assert: self polymorphicNodes size equals: 1.
	self assert: self polymorphicNodes first identicalTo: foldedClassNode
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testFormerPlaceOfAMethodIsNotPolymorphic [

	| setUpNode formerNode |
	setUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'A').
	formerNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'B').
	formerNode value: (RiceMoveOrigin definition: formerNode definition).
	self draw: setUpNode.
	self draw: formerNode.

	controller setSecondaryOutlineToAll: { setUpNode }.

	self assertEmpty: self polymorphicNodes
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testHoveringAClassOutlinesNoMethod [

	| classNode |
	classNode := self addClassNamed: 'A'.
	self draw: classNode.
	self draw: (self addMethodNamed: 'setUp' to: (self addClassNamed: 'B')).

	controller setSecondaryOutlineToAll: { classNode }.

	self assertEmpty: self polymorphicNodes
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testHoveringAMethodChangesTheBorderOfTheOnesWithTheSameSelector [

	| setUpNode otherSetUpNode tearDownNode |
	setUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'A').
	otherSetUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'B').
	tearDownNode := self addMethodNamed: 'tearDown' to: (self addClassNamed: 'C').
	{
		setUpNode.
		otherSetUpNode.
		tearDownNode } do: [ :node | self draw: node ].

	controller setSecondaryOutlineToAll: { setUpNode }.

	self assert: self polymorphicNodes size equals: 1.
	self assert: self polymorphicNodes first identicalTo: otherSetUpNode
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testHoveringAnotherMethodReplacesTheBordersOfTheSelectedOne [

	| setUpNode otherSetUpNode tearDownNode otherTearDownNode |
	setUpNode := self drawMethodNamed: 'setUp' inClassNamed: 'A'.
	otherSetUpNode := self drawMethodNamed: 'setUp' inClassNamed: 'B'.
	tearDownNode := self drawMethodNamed: 'tearDown' inClassNamed: 'C'.
	otherTearDownNode := self drawMethodNamed: 'tearDown' inClassNamed: 'D'.
	controller setPrimaryOutlineTo: setUpNode.

	controller setSecondaryOutlineToAll: { tearDownNode }.
	self assert: self polymorphicNodes size equals: 1.
	self assert: self polymorphicNodes first identicalTo: otherTearDownNode.

	controller setSecondaryOutlineToAll: #(  ).
	self assert: self polymorphicNodes asIdentitySet equals: (IdentitySet with: setUpNode with: otherSetUpNode)
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testHoveringTheSelectedMethodKeepsItsBorder [

	| setUpNode otherSetUpNode |
	setUpNode := self drawMethodNamed: 'setUp' inClassNamed: 'A'.
	otherSetUpNode := self drawMethodNamed: 'setUp' inClassNamed: 'B'.
	controller setPrimaryOutlineTo: setUpNode.

	controller setSecondaryOutlineToAll: { setUpNode }.

	self assert: self polymorphicNodes asIdentitySet equals: (IdentitySet with: setUpNode with: otherSetUpNode)
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testLeavingAMethodRestoresAShapeWithoutBorder [
	"A folded class has no border of its own: the borders are those of the boxes inside its shape."

	| setUpNode foldedClassNode |
	setUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'A').
	foldedClassNode := self addClassNamed: 'B'.
	self addMethodNamed: 'setUp' to: foldedClassNode.
	self draw: setUpNode.
	self draw: foldedClassNode.
	(shapes at: foldedClassNode) border: nil.
	controller setSecondaryOutlineToAll: { setUpNode }.

	controller setSecondaryOutlineToAll: #(  ).

	self assert: (shapes at: foldedClassNode) border isNil
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testLeavingAMethodRestoresTheBorders [

	| setUpNode otherSetUpNode originalBorder |
	setUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'A').
	otherSetUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'B').
	self draw: setUpNode.
	self draw: otherSetUpNode.
	originalBorder := RiAestheticsModel new innerBorder.
	(shapes at: otherSetUpNode) border: originalBorder.
	controller setSecondaryOutlineToAll: { setUpNode }.

	controller setSecondaryOutlineToAll: #(  ).

	self assert: (shapes at: otherSetUpNode) border identicalTo: originalBorder
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testMethodsInTheSameFoldedPackageKeepItsBorder [

	| setUpNode |
	setUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'A').
	self addMethodNamed: 'setUp' to: (self addClassNamed: 'B').
	self draw: packageNode.

	controller setSecondaryOutlineToAll: { setUpNode }.

	self assertEmpty: self polymorphicNodes
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testOutlineOfTheSelectedMethodStaysAroundItsBorder [
	"The shape of a method is a composite, whose extent includes its border, so the outline must follow the change of border."

	| setUpNode shape outline |
	setUpNode := self addMethodNamed: 'setUp' to: (self addClassNamed: 'A').
	shape := RSComposite new
		         shapes: { (RSBox new size: 14) };
		         model: setUpNode;
		         border: RiAestheticsModel new innerBorder;
		         yourself.
	canvas add: shape.
	shape addInteraction: controller.
	self drawMethodNamed: 'setUp' inClassNamed: 'B'.

	controller setPrimaryOutlineTo: setUpNode.

	outline := controller instVarNamed: 'primaryOutline'.
	self assert: outline extent equals: shape extent + RiAestheticsModel new outlineSize
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testSelectedMethodAloneKeepsItsBorder [

	| setUpNode |
	setUpNode := self drawMethodNamed: 'setUp' inClassNamed: 'A'.
	self drawMethodNamed: 'tearDown' inClassNamed: 'B'.

	controller setPrimaryOutlineTo: setUpNode.

	self assertEmpty: self polymorphicNodes
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testSelectedMethodKeepsTheBordersWhenTheMouseLeaves [

	| setUpNode otherSetUpNode |
	setUpNode := self drawMethodNamed: 'setUp' inClassNamed: 'A'.
	otherSetUpNode := self drawMethodNamed: 'setUp' inClassNamed: 'B'.
	controller setSecondaryOutlineToAll: { setUpNode }.

	controller setPrimaryOutlineTo: setUpNode.
	controller setSecondaryOutlineToAll: #(  ).

	self assert: self polymorphicNodes asIdentitySet equals: (IdentitySet with: setUpNode with: otherSetUpNode)
]

{ #category : 'tests' }
RiHighlightingControllerTest >> testUnselectingAMethodRestoresTheBorders [

	| setUpNode |
	setUpNode := self drawMethodNamed: 'setUp' inClassNamed: 'A'.
	self drawMethodNamed: 'setUp' inClassNamed: 'B'.
	controller setPrimaryOutlineTo: setUpNode.

	controller setPrimaryOutlineTo: nil.

	self assertEmpty: self polymorphicNodes
]
