"
I draw a small badge: one or more shapes on top of each other, usually a geometric shape with a letter inside. `RiAestheticsModel` uses me for the properties and variables of a class.

Add the shapes with `#addFilled:color:`, `#addBordered:color:` and `#addLabel:color:`, from back to front. Then ask for the result as a shape for the canvas (`#newRSComposite`) or as an image for a list or a tree (`#newForm`).

## Usage

Set the extent, the border and the scale of the label before adding shapes: they are read when a shape is added. Use a new generator for each badge, because the result holds my shapes and not copies.

## Variables

### Instance variables

- **extent** (`Point`): the size of the badge, in pixels.
- **foregroundColor** (`Color`): the text colour of the theme by default. I do not read it myself: each shape is given its colour.
- **backgroundColor** (`Color`): the colour behind the shapes of `#newRSComposite`.
- **border** (`RSBorder`): the border of the filled shapes, nil for none.
- **shapes** (`OrderedCollection of RSShape`): the shapes added so far, from back to front.
- **labelScale** (`Float`): the scale that makes the letter fit in the badge.
"
Class {
	#name : 'RiIconGenerator',
	#superclass : 'Object',
	#instVars : [
		'extent',
		'foregroundColor',
		'backgroundColor',
		'border',
		'shapes',
		'labelScale'
	],
	#category : 'Rita-Roassal3-Aesthetics',
	#package : 'Rita-Roassal3',
	#tag : 'Aesthetics'
}

{ #category : 'examples' }
RiIconGenerator class >> examples [
	| shapeSelectors instances textColor backColor |
	textColor := Smalltalk ui theme textColor.
	backColor := Smalltalk ui theme backgroundColor.
	
	shapeSelectors := #(circle diamond square hexagon).

	instances := #(S P T) flatCollect: [ :letter |
		shapeSelectors flatCollect: [ :s |
			| shape |
			shape := RSShapeFactory perform: s.
			{
			self new
				addFilled: shape color: textColor;
				addLabel: letter color: backColor;
				yourself.
			self new
				addBordered: shape color: textColor;
				addLabel: letter color: textColor;
				yourself.
			} ]].
	
	(instances collect: #newForm) inspect

]

{ #category : 'drawing' }
RiIconGenerator >> addBordered: aRSShape color: aColor [

	shapes add: 
		(aRSShape
			size: (extent - 1 asPoint);
			noPaint;
			border: (RSBorder new width: 1; color: aColor);
			yourself)

]

{ #category : 'drawing' }
RiIconGenerator >> addFilled: aRSShape color: aColor [

	shapes add: 
		(aRSShape
			size: extent;
			color: aColor;
			border: border;
			yourself)

]

{ #category : 'drawing' }
RiIconGenerator >> addLabel: aString color: aColor [

	shapes add: 
		((self labelWith: aString)
			color: aColor;
			yourself).

]

{ #category : 'accessing' }
RiIconGenerator >> backgroundColor [
	^ backgroundColor
]

{ #category : 'accessing' }
RiIconGenerator >> backgroundColor: aColor [
	backgroundColor := aColor
]

{ #category : 'accessing' }
RiIconGenerator >> border [
	^ border
]

{ #category : 'accessing' }
RiIconGenerator >> border: aRSBorder [
	border := aRSBorder
]

{ #category : 'accessing' }
RiIconGenerator >> extent [
	^ extent
]

{ #category : 'accessing' }
RiIconGenerator >> extent: aPoint [
	extent := aPoint
]

{ #category : 'accessing' }
RiIconGenerator >> foregroundColor [
	^ foregroundColor
]

{ #category : 'accessing' }
RiIconGenerator >> foregroundColor: aColor [
	foregroundColor := aColor
]

{ #category : 'initialization' }
RiIconGenerator >> initialize [

	| theme |
	super initialize.
	theme := Smalltalk ui theme.
	foregroundColor := theme textColor.
	backgroundColor := theme backgroundColor.

	extent := 16 @ 16.
	shapes := OrderedCollection new.
	labelScale := 0.08
]

{ #category : 'accessing' }
RiIconGenerator >> labelScale [
	^ labelScale
]

{ #category : 'accessing' }
RiIconGenerator >> labelScale: aFloat [
	labelScale := aFloat
]

{ #category : 'private' }
RiIconGenerator >> labelWith: aString [
	^ RSLabel new
		text: aString;
		bold;
		fontSize: 100;
		position: 0 @ -0.15;
		scaleBy: labelScale;
		extent: 1@1; "Important: fonts may exceed the height of the icon"
		yourself
]

{ #category : 'generation' }
RiIconGenerator >> newForm [
	^ self newMorph imageForm
]

{ #category : 'generation' }
RiIconGenerator >> newMorph [
	^ self newRSCanvas createMorph
		extent: extent;
		yourself
]

{ #category : 'generation' }
RiIconGenerator >> newRSCanvas [
	^ RSCanvas new
		addAll: shapes;
		color: Color transparent;
		yourself
]

{ #category : 'generation' }
RiIconGenerator >> newRSComposite [
	^ RSComposite new
		shapes: shapes;
		color: backgroundColor;
		yourself
]

{ #category : 'accessing' }
RiIconGenerator >> shapes [
	^ shapes
]
