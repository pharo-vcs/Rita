"
I am the legend of the diff canvas: I explain its colours, boxes, badges, method bars and outlines.

I stay in the top left corner of the canvas whatever the zoom. Folded, I show only my title; a click on my title unfolds me, and another click folds me again. I build every sample with the same `RiAestheticsModel` methods as the canvas, so I look like what I describe.

The canvas is rebuilt each time the diff changes, and me with it. To keep me folded or unfolded across rebuilds, my owner gives my state with `#isExpanded:` and stores it again in the block given to `#whenToggledDo:`:
```
(RiLegend aesthetics: anAestheticsModel)
	isExpanded: aRootModel showLegend;
	whenToggledDo: [ :isExpanded | aRootModel showLegend: isExpanded ];
	renderIn: aCanvas
```

Instance variables:
- aesthetics: the `RiAestheticsModel` that gives my colours and sample shapes.
- canvas: the canvas I am shown in.
- shape: my fixed shape in the canvas, replaced at each fold or unfold.
- isExpanded: whether I show my contents or only my title.
- toggleBlock: a block called with isExpanded after each fold or unfold.
"
Class {
	#name : 'RiLegend',
	#superclass : 'Object',
	#instVars : [
		'aesthetics',
		'canvas',
		'shape',
		'isExpanded',
		'toggleBlock'
	],
	#category : 'Rita-Roassal3-Legend',
	#package : 'Rita-Roassal3',
	#tag : 'Legend'
}

{ #category : 'instance creation' }
RiLegend class >> aesthetics: anAestheticsModel [

	^ self new
		  aesthetics: anAestheticsModel;
		  yourself
]

{ #category : 'private' }
RiLegend >> addShape [

	shape := self newLegendShape.
	shape isFixed: true.
	canvas addShape: shape.
	shape translateTopLeftTo: self gap asPoint
]

{ #category : 'initialization' }
RiLegend >> aesthetics: anAestheticsModel [

	aesthetics := anAestheticsModel
]

{ #category : 'rows' }
RiLegend >> boxRows [

	^ {
		  (self newRow: (self newIconSample: #class) label: 'Class').
		  (self newRow: (self newIconSample: #trait) label: 'Trait').
		  (self newRow: (self newIconSample: #group) label: 'Methods added to a class of another package').
		  (self newRow: (self newIconSample: #package) label: 'Package: a rectangle around its classes,').
		  (self newNote: 'or a small box when folded').
		  (self newRow: (self newIconSample: #book) label: 'Files').
		  (self newRow: (self newBorderSample: aesthetics colorForLineInsert) label: 'Border: the change of the box').
		  (self newRow: (self newBorderSample: aesthetics colorForLineNoModification) label: 'Gray border: only its contents changed').
		  (self
			   newRow: (RSBox new
				    noPaint;
				    size: aesthetics widthForMethod;
				    border: aesthetics tinyBoxBorder;
				    yourself)
			   label: 'Untouched class, method or variable,').
		  (self newNote: 'shown as chosen in the settings').
		  (self newRow: self newSubclassSample label: 'Subclass, under its superclass').
		  (self newNote: 'in the same package').
		  (self newNote: 'Double-click a box to fold or unfold it') }
]

{ #category : 'rows' }
RiLegend >> changeRows [

	^ {
		  (self newRow: (self newFilledSample: aesthetics colorForLineInsert) label: 'Added').
		  (self newRow: (self newFilledSample: aesthetics colorForLineRemove) label: 'Removed').
		  (self newRow: (self newFilledSample: aesthetics colorForLineModification) label: 'Modified').
		  (self newRow: (self newFilledSample: aesthetics colorForLineMove) label: 'Moved').
		  (self newRow: (self newFilledSample: aesthetics colorForLineRename) label: 'Renamed').
		  (self newRow: (self newFilledSample: aesthetics colorForLineNoModification) label: 'Unchanged,').
		  (self newNote: 'or the former place of what moved;').
		  (self newNote: 'hover it to see where it went').
		  (self
			   newRow: ((self newFilledSample: aesthetics backgroundColor)
				    border: aesthetics innerBorderLowImpact;
				    yourself)
			   label: 'Change without effect on behaviour,').
		  (self newNote: 'such as formatting or a comment') }
]

{ #category : 'rows' }
RiLegend >> classContentRows [

	^ {
		  (self newRow: (self newPropertySample: 'S') label: 'Superclass, when not Object').
		  (self newRow: (self newPropertySample: 'T') label: 'Traits').
		  (self newRow: (self newPropertySample: 'T.') label: 'Class-side traits').
		  (self newRow: (self newPropertySample: 'K') label: 'Kind, such as variable or bytes').
		  (self newRow: (self newPropertySample: 'p') label: 'Package').
		  (self newRow: (self newPropertySample: 't') label: 'Package tag').
		  (self newRow: (self newPropertySample: 'C') label: 'Comment').
		  (self newRow: (self newVariableSample: ' ') label: 'Instance variable').
		  (self newRow: (self newVariableSample: 'C') label: 'Class variable').
		  (self newRow: (self newVariableSample: 'I') label: 'Class-side instance variable').
		  (self newRow: (self newVariableSample: 'P') label: 'Shared pool').
		  (self newNote: 'Their colour is their change') }
]

{ #category : 'private' }
RiLegend >> gap [

	^ 6
]

{ #category : 'initialization' }
RiLegend >> initialize [

	super initialize.
	isExpanded := false.
	toggleBlock := [ :expanded |  ]
]

{ #category : 'accessing' }
RiLegend >> isExpanded [

	^ isExpanded
]

{ #category : 'accessing' }
RiLegend >> isExpanded: aBoolean [
	"Set whether I show my contents or only my title. Give it before #renderIn:."

	isExpanded := aBoolean
]

{ #category : 'private' }
RiLegend >> maxSectionsWidth [
	"Answer the width the sections can take without going past the right side of the canvas: it leaves my margin and my padding on both sides."

	^ canvas extent x - (self gap * 4)
]

{ #category : 'rows' }
RiLegend >> methodRows [

	| methodShapeCreator |
	methodShapeCreator := RiMethodShapeCreatorVisitor aesthetics: aesthetics.
	^ {
		  (self
			   newRow: (RSBox new
				    extent: aesthetics widthForMethod @ (8 * methodShapeCreator heightScale);
				    color: aesthetics colorForLineInsert;
				    yourself)
			   label: 'Method: its height is its number of lines').
		  (self
			   newRow: (methodShapeCreator newForPatchSequence: {
				    (#equal -> nil).
				    (#equal -> nil).
				    (#insert -> nil).
				    (#insert -> nil).
				    (#equal -> nil).
				    (#remove -> nil).
				    (#equal -> nil).
				    (#equal -> nil) })
			   label: 'Modified method: its added and removed lines').
		  (self
			   newRow: (RSBox new
				    extent: aesthetics widthForMethod @ (8 * methodShapeCreator heightScale);
				    color: aesthetics colorForLineNoModification;
				    border: aesthetics renameBorder;
				    yourself)
			   label: 'Renamed method, in the same class').
		  (self newRow: (aesthetics shapeForMethodStereotypeLabeled: 'C') label: 'Class-side method').
		  (self newRow: (aesthetics shapeForMethodStereotypeLabeled: 'T') label: 'Test method') }
]

{ #category : 'samples' }
RiLegend >> newBorderSample: aColor [

	^ RSBox new
		  noPaint;
		  extent: self sampleWidth @ aesthetics widthForMethod;
		  border: (aesthetics classBoxBorder
			   color: (aesthetics foregroundColorMixedWith: aColor);
			   yourself);
		  yourself
]

{ #category : 'samples' }
RiLegend >> newFilledSample: aColor [

	^ RSBox new
		  extent: aesthetics widthForMethod asPoint;
		  color: aColor;
		  yourself
]

{ #category : 'samples' }
RiLegend >> newIconSample: aSymbol [

	^ aesthetics shapeForIcon: (self iconNamed: aSymbol)
]

{ #category : 'shape building' }
RiLegend >> newLabel: aString [

	^ RSLabel new
		  text: aString;
		  color: aesthetics foregroundColor;
		  fontSize: 10;
		  yourself
]

{ #category : 'shape building' }
RiLegend >> newLegendShape [

	| shapes |
	shapes := RSGroup with: self newTitle.
	isExpanded ifTrue: [ shapes add: self newSections ].
	RSVerticalLineLayout new
		gapSize: self gap;
		on: shapes.
	^ RSComposite new
		  shapes: shapes;
		  color: (aesthetics backgroundColor alpha: 0.9);
		  border: (RSBorder new
			   color: aesthetics secondaryTextColor;
			   width: 1;
			   yourself);
		  padding: self gap;
		  yourself
]

{ #category : 'shape building' }
RiLegend >> newNote: aString [
	"Answer a row without sample, its text dimmed, that completes the rows above it."

	| row |
	row := self
		       newRow: (RSBox new
			        noPaint;
			        extent: 1 @ 1;
			        yourself)
		       label: aString.
	row shapes last color: aesthetics secondaryTextColor.
	^ row
]

{ #category : 'samples' }
RiLegend >> newOutlineSample: aColor [

	^ RSBox new
		  noPaint;
		  extent: aesthetics widthForMethod asPoint;
		  border: (RSBorder new
			   color: aColor;
			   width: 2;
			   yourself);
		  yourself
]

{ #category : 'samples' }
RiLegend >> newPropertySample: aString [

	^ aesthetics shapeForClassPropertyLabeled: aString color: aesthetics colorForLineNoModification border: aesthetics innerBorder
]

{ #category : 'shape building' }
RiLegend >> newRow: aShape label: aString [

	| slot shapes |
	slot := RSBox new
		        noPaint;
		        extent: self sampleWidth @ aShape height;
		        yourself.
	aShape position: slot position.
	shapes := RSGroup
		          with: (RSComposite new
			           shapes: {
				           slot.
				           aShape };
			           yourself)
		          with: (self newLabel: aString).
	RSHorizontalLineLayout new
		gapSize: self gap;
		alignMiddle;
		on: shapes.
	^ shapes asShape
]

{ #category : 'shape building' }
RiLegend >> newSection: aString rows: aCollection [

	| shapes |
	shapes := RSGroup with: ((self newLabel: aString)
		           bold;
		           yourself).
	shapes addAll: aCollection.
	RSVerticalLineLayout new
		gapSize: self gap / 2;
		on: shapes.
	^ shapes asShape
]

{ #category : 'shape building' }
RiLegend >> newSections [

	| sections |
	sections := RSGroup new
		            add: (self newSection: 'Changes' rows: self changeRows);
		            add: (self newSection: 'Boxes' rows: self boxRows);
		            add: (self newSection: 'Inside a class' rows: self classContentRows);
		            add: (self newSection: 'Methods' rows: self methodRows);
		            add: (self newSection: 'Outlines' rows: self outlineRows);
		            yourself.
	RSFlowLayout new
		gapSize: self gap * 3;
		maxWidth: self maxSectionsWidth;
		on: sections.
	^ sections asShape
]

{ #category : 'samples' }
RiLegend >> newShadowedSample [

	| shadow |
	shadow := (self newFilledSample: aesthetics backgroundColor)
		          color: (aesthetics backgroundColor alpha: 0.75);
		          yourself.
	^ RSComposite new
		  shapes: {
			  (self newFilledSample: aesthetics colorForLineInsert).
			  shadow };
		  yourself
]

{ #category : 'samples' }
RiLegend >> newSubclassSample [

	| marker line |
	marker := RSMarker new
		          shape: (RSShapeFactory triangle
			           color: aesthetics backgroundColor;
			           border: aesthetics innerBorder;
			           size: aesthetics gapFromClassToSubclass / 3;
			           yourself);
		          offset: aesthetics gapFromClassToSubclass / 6;
		          yourself.
	line := RSLine new
		        startPoint: 0 @ 0;
		        endPoint: 0 @ (aesthetics widthForMethod * 1.5);
		        border: aesthetics innerBorder;
		        markerStart: marker;
		        yourself.
	^ RSComposite new
		  shapes: { line };
		  yourself
]

{ #category : 'shape building' }
RiLegend >> newTitle [

	^ (self newLabel: (isExpanded ifTrue: [ 'Hide legend' ] ifFalse: [ 'Show legend' ]))
		  bold;
		  when: RSMouseClick do: [ self toggle ] for: self;
		  yourself
]

{ #category : 'samples' }
RiLegend >> newVariableSample: aString [

	^ aesthetics shapeForClassVariableLabeled: aString color: aesthetics colorForLineNoModification border: aesthetics innerBorder
]

{ #category : 'rows' }
RiLegend >> outlineRows [

	^ {
		  (self newRow: (self newOutlineSample: aesthetics outlineColor) label: 'Selected or hovered').
		  (self
			   newRow: ((self newFilledSample: aesthetics colorForLineInsert)
				    border: aesthetics polymorphicBorder;
				    yourself)
			   label: 'Same selector as the hovered or').
		  (self newNote: 'selected method, or a folded box').
		  (self newNote: 'that holds one').
		  (self newRow: (self newOutlineSample: aesthetics temporaryOutlineColor) label: 'Just folded or unfolded').
		  (self newRow: self newShadowedSample label: 'Unchecked in the tree') }
]

{ #category : 'rendering' }
RiLegend >> renderIn: aCanvas [
	"Add me in the top left corner of aCanvas, and lay me out again when its extent changes."

	canvas := aCanvas.
	self addShape.
	canvas when: RSExtentChangedEvent do: [ self replaceShape ] for: self
]

{ #category : 'private' }
RiLegend >> replaceShape [

	shape remove.
	self addShape.
	canvas signalUpdate
]

{ #category : 'private' }
RiLegend >> sampleWidth [

	^ aesthetics widthForMethod * 2
]

{ #category : 'actions' }
RiLegend >> toggle [

	isExpanded := isExpanded not.
	self replaceShape.
	toggleBlock value: isExpanded
]

{ #category : 'accessing' }
RiLegend >> whenToggledDo: aBlock [
	"Call aBlock with my new state, true if I am unfolded, each time a click folds or unfolds me."

	toggleBlock := aBlock
]
