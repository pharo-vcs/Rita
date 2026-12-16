"
I decide how a diff looks: the colours, borders, sizes, icons and badges of the canvas, and the text diffs of its popups. The renderer, the legend and the tree all ask me, so that the same change looks the same everywhere.

`RiSpApplication` creates one instance of me, and the presenters reach it with `RiPresenter>>#aesthetics`.

## Implementation Notes

My colours come from the theme of the image. The borders and the colours of the text diffs are computed once, when I am created: after a change of theme, they stay as they were until Rita is opened again.

`RiLegend` uses my methods for its samples but has its own list of rows: a new shape, colour or border needs a row there too.

## Variables

### Instance variables

- **innerBorder** (`RSBorder`): the border of a method, variable or property with a change.
- **innerBorderLowImpact** (`RSBorder`): the dashed border of a change without effect on behaviour.
- **tinyBoxBorder** (`RSBorder`): the thin dashed border of an element without change.
- **colorMap** (`Dictionary of Symbol to Color`): the colour of the added and removed lines of a text diff.
- **inlinecolorMap** (`Dictionary of Symbol to Color`): the colour of what changed inside the lines of a text diff.
- **iceDefinitionIconVisitor** (`RiIceDefinitionIconVisitor`): gives the icon of each kind of entity.
- **iceOperationColorVisitor** (`RiIceOperationColorVisitor`): gives the colour of each kind of change.
"
Class {
	#name : 'RiAestheticsModel',
	#superclass : 'Object',
	#instVars : [
		'innerBorder',
		'innerBorderLowImpact',
		'tinyBoxBorder',
		'colorMap',
		'inlinecolorMap',
		'iceDefinitionIconVisitor',
		'iceOperationColorVisitor'
	],
	#category : 'Rita-Roassal3-Aesthetics',
	#package : 'Rita-Roassal3',
	#tag : 'Aesthetics'
}

{ #category : 'diff morph creation' }
RiAestheticsModel >> asContentsToDiff: aString [
	| limit |
	limit := 1000.
	aString size <= limit
		ifTrue: [ ^ aString ].
	^ String
		streamContents: [ :stream | 
			stream
				nextPutAll: (aString first: limit);
				cr;
				nextPutAll: '...etc...' ]
]

{ #category : 'colors' }
RiAestheticsModel >> backgroundColor [
	^ self currentTheme backgroundColor
]

{ #category : 'accessing' }
RiAestheticsModel >> classBoxBorder [
	^ RSBorder new
		width: 1.5;
		joinMiter; 
		yourself 
]

{ #category : 'accessing' }
RiAestheticsModel >> classRowMargin [
	"Answer the margin around a row of methods, variables or properties. A row clips its contents, so the margin leaves room for the outlines drawn around them."

	^ self outlineSize asMargin
]

{ #category : 'colors' }
RiAestheticsModel >> colorForLineInsert [
	^ self insertColor mixed: 0.7 with: self foregroundColor
]

{ #category : 'colors' }
RiAestheticsModel >> colorForLineModification [
	^ self modificationColor alphaMixed: 0.7 with: self foregroundColor
]

{ #category : 'colors' }
RiAestheticsModel >> colorForLineMove [

	^ self moveColor mixed: 0.7 with: self foregroundColor
]

{ #category : 'colors' }
RiAestheticsModel >> colorForLineNoModification [
	^ Color gray
]

{ #category : 'colors' }
RiAestheticsModel >> colorForLineRemove [
	^ self removeColor mixed: 0.7 with: self foregroundColor
]

{ #category : 'colors' }
RiAestheticsModel >> colorForLineRename [

	^ self renameColor mixed: 0.7 with: self foregroundColor
]

{ #category : 'diff morph creation' }
RiAestheticsModel >> columnMorphWithAll: someMorphs [

	^ PanelMorph new
		changeTableLayout;
		vResizing: #shrinkWrap;
		hResizing: #spaceFill;
		listDirection: #topToBottom;
		cellPositioning: #topLeft;
		cellInset: 0;
		color: self currentTheme lightBackgroundColor;
		addAllMorphs: someMorphs;
		yourself
]

{ #category : 'accessing' }
RiAestheticsModel >> currentTheme [
	^ Smalltalk ui theme
]

{ #category : 'colors' }
RiAestheticsModel >> diffColorWithHue: anInteger [

	| reference |
	reference := self currentTheme diffRemovedLinesBackgroundColor.
	^ Color
		  h: anInteger
		  s: reference saturation
		  v: reference brightness
		  alpha: reference alpha
]

{ #category : 'diff morph creation' }
RiAestheticsModel >> diffMorphFor: iceNode [

	| oldString newString morph |
	oldString := self asContentsToDiff: iceNode value oldContents.
	newString := self asContentsToDiff: iceNode value newContents.
	morph := self scrolledUnifiedDiffMorph.
	self fillUnifiedDiff: morph textArea from: oldString to: newString.
	^ morph
]

{ #category : 'colors' }
RiAestheticsModel >> fillColorFor: iceNode [
	^ iceNode value accept: iceOperationColorVisitor
]

{ #category : 'colors' }
RiAestheticsModel >> fillColorOrTransparentFor: iceNode [
	"Answer the colour of the change of iceNode, or no colour when it has no change, as an untouched element."

	^ iceNode value hasChanges ifTrue: [ self fillColorFor: iceNode ] ifFalse: [ Color transparent ]
]

{ #category : 'diff morph creation' }
RiAestheticsModel >> fillUnifiedDiff: textArea from: from to: to [

	| diff |
	diff := RiUnifiedStringDiff new
		oldString: from;
		newString: to;
		build;
		yourself.

	textArea
		removeAllSegments;
		setTextWith: diff unifiedString;
		font: StandardFonts codeFont. "Don't know why it's necessary to set font again"

	diff lineJoins do: [:each |
		colorMap at: each kindSymbol ifPresent: [ :color |
			textArea addSegment: ((RiRubricTextSegment from: each fromIndex to: each toIndex)
				color: color;
				yourself).
		] ].

	diff inlineJoins do: [:each |
		inlinecolorMap at: each kindSymbol ifPresent: [ :color |
			textArea addSegment: ((RubPlainSegmentMorph from: each fromIndex to: each toIndex)
				color: color;
				yourself).
		] ].

]

{ #category : 'colors' }
RiAestheticsModel >> foregroundColor [
	^ self currentTheme textColor
]

{ #category : 'colors' }
RiAestheticsModel >> foregroundColorFor: iceNode [

	self flag: #todo. "HACK to avoid using blue in classes with a change in definition."
	(iceNode isNotEmpty and: [ iceNode value isModification ]) ifTrue: [ ^ self colorForLineNoModification ].

	^ self foregroundColorMixedWith: (iceNode value accept: iceOperationColorVisitor)
]

{ #category : 'colors' }
RiAestheticsModel >> foregroundColorMixedWith: aColor [
	^ aColor
		mixed: 0.8
		with: self foregroundColor
]

{ #category : 'accessing' }
RiAestheticsModel >> gapBetweenClassesOfPackage [
	"Answer the gap, in pixels, between the hierarchies and the classes without hierarchy inside an unfolded package."

	^ self gapFromClassToSubclass
]

{ #category : 'accessing' }
RiAestheticsModel >> gapBetweenHierarchies [
	"Tricky: This gap is expressed as a ratio of the average size of elements. See RSRectanglePackLayout."

	^ 0.2
]

{ #category : 'accessing' }
RiAestheticsModel >> gapBetweenMethods [
	^ 4

]

{ #category : 'accessing' }
RiAestheticsModel >> gapFromClassToSubclass [
	^ 15
]

{ #category : 'accessing' }
RiAestheticsModel >> gapFromSubclassToSibling [
	^ self gapFromClassToSubclass / 2
]

{ #category : 'icons' }
RiAestheticsModel >> geometryForClassProperty [
	^ RSShapeFactory pentagon
		cornerRadii: 1;
		yourself
]

{ #category : 'icons' }
RiAestheticsModel >> geometryForClassVariable [
	^ RSShapeFactory triangle
		cornerRadii: 1;
		yourself
]

{ #category : 'colors' }
RiAestheticsModel >> iceOperationColorVisitor [
	^ iceOperationColorVisitor
]

{ #category : 'icons' }
RiAestheticsModel >> iconForClassPropertyDefinition: iceDefinition [
	^ RiIconGenerator new
		extent: 12 asPoint;
		foregroundColor: self foregroundColor;
		backgroundColor: self backgroundColor;
		addBordered: self geometryForClassProperty
			color: self foregroundColor;
		addLabel: (self iconTitleForClassPropertyDefinition: iceDefinition)
			color: self foregroundColor;
		newForm
]

{ #category : 'icons' }
RiAestheticsModel >> iconForClassVariableDefinition: iceDefinition [
	^ RiIconGenerator new
		extent: 12 asPoint;
		foregroundColor: self foregroundColor;
		backgroundColor: self backgroundColor;
		addBordered: self geometryForClassVariable
			color: self foregroundColor;
		addLabel: (self iconTitleForClassVariableDefinition: iceDefinition)
			color: self foregroundColor;
		newForm

]

{ #category : 'icons' }
RiAestheticsModel >> iconForDefinition: iceDefinition [
	^ iceDefinition accept: iceDefinitionIconVisitor
]

{ #category : 'icons' }
RiAestheticsModel >> iconForFiles [
	^ self iconNamed: #book
]

{ #category : 'icons' }
RiAestheticsModel >> iconTitleForClassPropertyDefinition: iceDefinition [

	| mapping |
	mapping := {
		#source -> ' '.
		#superclassName -> 'S'.
		#category -> ' '.
		#type -> 'K'.
		#comment -> 'C'.
		#traitComposition -> 'T'.
		#classTraitComposition -> 'T.' 
		} asDictionary.

	^ mapping 
		at: iceDefinition propertyName
		ifAbsent: [ iceDefinition propertyName first: 1 ]
]

{ #category : 'icons' }
RiAestheticsModel >> iconTitleForClassVariableDefinition: iceDefinition [

	| mapping |
	mapping := {
		#instance -> ' '.
		#class -> 'C'.
		#classInstance -> 'I'.
		#pool -> 'P'.
		} asDictionary.

	^ mapping at: iceDefinition typeToShow
]

{ #category : 'initialization' }
RiAestheticsModel >> initialize [
	super initialize.

	innerBorder := RSBorder new color: self foregroundColor; width: 0.75; yourself.
	innerBorderLowImpact := innerBorder copy dashArray: #(2); yourself.
	iceOperationColorVisitor := RiIceOperationColorVisitor newForAesthetics: self.
	iceDefinitionIconVisitor := RiIceDefinitionIconVisitor newForAesthetics: self.

	tinyBoxBorder := RSBorder new
		width: 1;
		color: self foregroundColor;
		joinMiter;
		dashArray: #(1); 
		yourself.

	colorMap := {
		#insert -> self insertColor.
		#remove -> self removeColor.
		} asDictionary.
	
	inlinecolorMap := {
		#insert -> self insertColor.
		#remove -> self removeColor.
		} asDictionary 
]

{ #category : 'accessing' }
RiAestheticsModel >> innerBorder [
	^ innerBorder
]

{ #category : 'accessing' }
RiAestheticsModel >> innerBorderFor: iceNode [
	"Answer the border of a method, a variable or a property: dashed and thin when it has no change, purple when it was renamed, dashed when its change has no effect on behaviour."

	iceNode value hasChanges ifFalse: [ ^ self tinyBoxBorder ].
	iceNode value isRename ifTrue: [ ^ self renameBorder ].
	^ iceNode value isOnlyLowImpact ifTrue: [ innerBorderLowImpact ] ifFalse: [ innerBorder ]
]

{ #category : 'accessing' }
RiAestheticsModel >> innerBorderLowImpact [
	^ innerBorderLowImpact
]

{ #category : 'colors' }
RiAestheticsModel >> insertColor [
	^ "self backgroundColorMixedWith:" self currentTheme diffAdditionalLineBackgroundColor
]

{ #category : 'colors' }
RiAestheticsModel >> modificationColor [

	^ self diffColorWithHue: 240
]

{ #category : 'colors' }
RiAestheticsModel >> moveColor [
	"Answer an amber with the saturation and brightness of the theme's diff colours."

	^ self diffColorWithHue: 35
]

{ #category : 'colors' }
RiAestheticsModel >> outlineColor [
	^ self currentTheme selectionColor
]

{ #category : 'accessing' }
RiAestheticsModel >> outlineSize [
	^ 4
]

{ #category : 'sizes' }
RiAestheticsModel >> packagePadding [
	"Answer the space between the rectangle of an unfolded package and its title and contents."

	^ 10
]

{ #category : 'diff morph creation' }
RiAestheticsModel >> pathMorphWith: iceNode [

	| separator segments |
	segments := iceNode withAllParentNodes collect: [:each | each value name ].

	separator :=
		' / ' asText 
"			addAttribute: (TextColor color: Smalltalk ui theme caretColor); "
			addAttribute: TextEmphasis bold;
			yourself.
	
	^ (separator join: (segments collect: [ :each | each asString asText ])) 
		asMorph
		margins: 5 asMargin;
		lock: true;
		yourself
]

{ #category : 'accessing' }
RiAestheticsModel >> polymorphicBorder [
	"Answer the border given to the methods with the same selector as the hovered one: thicker than the others, and of a vivid pink far from the colours of the changes and of the selection."

	^ RSBorder new
		  joinMiter;
		  color: (Color h: 325 s: 0.8 v: 0.9);
		  width: 3;
		  yourself
]

{ #category : 'diff morph creation' }
RiAestheticsModel >> popupDiffMorphFor: iceNode [

	| font diffMorph |
	font := LogicalFont 
		familyName: StandardFonts codeFont familyName
		pointSize: 7.
	diffMorph := (self diffMorphFor: iceNode)
		font: font;
		hScrollbarShowNever;
		vScrollbarShowNever;
		yourself.

	^ (self popupMorphFor: iceNode wrapping: diffMorph)
			extent: 500 @ (diffMorph textArea height min: 400);
			yourself
]

{ #category : 'diff morph creation' }
RiAestheticsModel >> popupMorphFor: iceNode wrapping: aMorph [

	| topText |
	topText := iceNode value definition ritaAsText.
	topText := topText asText allBold.
	^ (self columnMorphWithAll: {
			topText asMorph.
			aMorph
		})
		yourself
]

{ #category : 'diff morph creation' }
RiAestheticsModel >> popupNoModificationMorphFor: iceNode [

	| messageMorph |
	messageMorph := 
		('<1p> change(s) inside' expandMacrosWith: iceNode children size) asMorph
"			backgroundColor: self currentTheme backgroundColor;"
			yourself.
	^ (self
		  popupMorphFor: iceNode
		  wrapping: messageMorph)
		extent: 300@50;
		yourself
]

{ #category : 'colors' }
RiAestheticsModel >> removeColor [
	^ "self backgroundColorMixedWith:" self currentTheme diffRemovedLinesBackgroundColor
]

{ #category : 'accessing' }
RiAestheticsModel >> renameBorder [
	"Answer the border of a renamed method: thicker than the others, so that its colour shows."

	^ innerBorder copy
		  color: self colorForLineRename;
		  width: 2;
		  yourself
]

{ #category : 'colors' }
RiAestheticsModel >> renameColor [
	"Answer a purple with the saturation and brightness of the theme's diff colours."

	^ self diffColorWithHue: 290
]

{ #category : 'accessing' }
RiAestheticsModel >> rowForChange: iceNode [
	^ (String streamContents: [:stream |
		stream
			space;
			nextPutAll: iceNode value name.
		iceNode children ifNotEmpty: [ :c |
			stream
				nextPutAll: '  (';
				print: c size;
				nextPutAll: ')' ] ]) asMorph
]

{ #category : 'diff morph creation' }
RiAestheticsModel >> scrolledUnifiedDiffMorph [
	^ RubScrolledTextMorph new
		beReadOnly;
		beWrapped;
		margins: (Margin top: 0 left: 4 bottom: 0 right: 4);
		hResizing: #spaceFill;
		vResizing: #spaceFill;
		yourself
]

{ #category : 'colors' }
RiAestheticsModel >> secondaryTextColor [
	^ "self currentTheme caretColor mixed: 0.3 with: "
	self currentTheme textColor alpha: 0.6
]

{ #category : 'icons' }
RiAestheticsModel >> shapeForClassProperty: iceNode [
	"Answer the badge of a property of a class, such as its superclass, empty when it has no change."

	^ self shapeForClassPropertyDefinition: iceNode value definition color: (self fillColorOrTransparentFor: iceNode) border: (self innerBorderFor: iceNode)
]

{ #category : 'icons' }
RiAestheticsModel >> shapeForClassPropertyDefinition: iceDefinition color: aColor border: aBorder [

	^ self shapeForClassPropertyLabeled: (self iconTitleForClassPropertyDefinition: iceDefinition) color: aColor border: aBorder
]

{ #category : 'icons' }
RiAestheticsModel >> shapeForClassPropertyLabeled: aString color: aColor border: aBorder [
	"Answer the pentagon that stands for a part of a class definition, such as its superclass, with aString inside."

	^ RiIconGenerator new
		  extent: self widthForMethod asPoint;
		  border: aBorder;
		  labelScale: 0.08;
		  addFilled: self geometryForClassProperty color: aColor;
		  addLabel: aString color: self foregroundColor;
		  newRSComposite
]

{ #category : 'icons' }
RiAestheticsModel >> shapeForClassVariable: iceNode [
	"Answer the shape of a variable, empty when it has no change."

	^ self shapeForClassVariableDefinition: iceNode value definition color: (self fillColorOrTransparentFor: iceNode) border: (self innerBorderFor: iceNode)
]

{ #category : 'icons' }
RiAestheticsModel >> shapeForClassVariableDefinition: iceDefinition color: aColor border: aBorder [
	"	| shape |
	shape := RSPolygon new
			points: {(-0.25@1.75). (0.616025403784439@0.25). (-1.1160254037844388@0.25)};
			cornerRadii: 1.5;
			yourself."

	"^^^ Generated (initially) by: (RSPolygon 
			generateUnitNgonPoints: 3
			rotation: Float pi) collect: [ :each | each + (-0.25@0.75) ]"

	^ self shapeForClassVariableLabeled: (self iconTitleForClassVariableDefinition: iceDefinition) color: aColor border: aBorder
]

{ #category : 'icons' }
RiAestheticsModel >> shapeForClassVariableLabeled: aString color: aColor border: aBorder [
	"Answer the triangle that stands for a variable of a class, with aString inside to tell its kind."

	^ RiIconGenerator new
		  extent: self widthForMethod asPoint;
		  border: aBorder;
		  labelScale: 0.05;
		  addFilled: self geometryForClassVariable color: aColor;
		  addLabel: aString color: self foregroundColor;
		  newRSComposite
]

{ #category : 'icons' }
RiAestheticsModel >> shapeForDefinition: iceDefinition [
	^ self shapeForIcon: (self iconForDefinition: iceDefinition)
]

{ #category : 'icons' }
RiAestheticsModel >> shapeForIcon: aForm [
	^ RSBitmap new
		form: aForm;
		scaleBy: 0.7;
		yourself
]

{ #category : 'shape building' }
RiAestheticsModel >> shapeForMethodStereotypeLabeled: aString [

	^ RiIconGenerator new
		extent: self widthForMethod asPoint;
		labelScale: 0.08;
		addFilled: RSShapeFactory box
			color: self foregroundColor;
		addLabel: aString
			color: self backgroundColor;
		newRSComposite
]

{ #category : 'colors' }
RiAestheticsModel >> temporaryOutlineColor [
	
	^ Color yellow
]

{ #category : 'accessing' }
RiAestheticsModel >> tinyBoxBorder [
	^ tinyBoxBorder
]

{ #category : 'accessing' }
RiAestheticsModel >> widthForMethod [
	^ 14
]
