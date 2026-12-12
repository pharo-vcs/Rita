"
I build the shape of a method on the canvas from the operation that changed it. A method is a bar whose height follows its number of lines: plain when the method was added or removed, with a coloured row per changed line when it was modified. An unchanged method and the former place of a moved one are small squares.

`RiTorchRenderer` uses me for the canvas, and `RiLegend` for its samples.

## Variables

### Instance variables

- **colorMap** (`Dictionary of Symbol to Color`): the colour of the rows of the added and removed lines.
- **aesthetics** (`RiAestheticsModel`): gives the colours and the width of the bars.
"
Class {
	#name : 'RiMethodShapeCreatorVisitor',
	#superclass : 'RiceTreeVisitor',
	#instVars : [
		'colorMap',
		'aesthetics'
	],
	#category : 'Rita-Roassal3-Rendering',
	#package : 'Rita-Roassal3',
	#tag : 'Rendering'
}

{ #category : 'instance creation' }
RiMethodShapeCreatorVisitor class >> aesthetics: anObject [
	^ self basicNew
		initialize: anObject;
		yourself
]

{ #category : 'accessing' }
RiMethodShapeCreatorVisitor >> heightForMethod: node [
	^ node definition linesOfCode * self heightScale
]

{ #category : 'accessing' }
RiMethodShapeCreatorVisitor >> heightScale [
	^ 3
]

{ #category : 'initialization' }
RiMethodShapeCreatorVisitor >> initialize: aRiAestheticsModel [
	self initialize.
	aesthetics := aRiAestheticsModel.

	colorMap := {
		#insert -> (aesthetics colorForLineInsert).
		#remove -> (aesthetics colorForLineRemove).
		} asDictionary
]

{ #category : 'accessing' }
RiMethodShapeCreatorVisitor >> newForPatchSequence: patchSequence [

	^ self newForPatchSequence: patchSequence background: Color transparent
]

{ #category : 'accessing' }
RiMethodShapeCreatorVisitor >> newForPatchSequence: patchSequence background: aColor [
	"Answer a bar with a row per line of patchSequence: the colour of the added and removed lines, aColor for the others."

	| scale canvas |
	scale := self widthForMethod @ self heightScale.
	canvas := FormCanvas extent: 1 @ patchSequence size * scale.
	canvas fillColor: aColor.
	patchSequence withIndexDo: [ :each :index |
		colorMap at: each key ifPresent: [ :color |
			| rect |
			rect := 0 @ (index - 1) corner: 1 @ index.
			canvas fillRectangle: (rect scaleBy: scale) color: color ] ].

	^ RSBitmap new
		  form: (canvas
			   finish;
			   form);
		  yourself
]

{ #category : 'accessing' }
RiMethodShapeCreatorVisitor >> newForPlain: anIceChange [

	^ self newForPlain: anIceChange color: (aesthetics fillColorFor: anIceChange)
]

{ #category : 'accessing' }
RiMethodShapeCreatorVisitor >> newForPlain: anIceChange color: aColor [

	^ RSBox new
		  extent: self widthForMethod @ (self heightForMethod: anIceChange);
		  color: aColor;
		  yourself
]

{ #category : 'visiting' }
RiMethodShapeCreatorVisitor >> visitAddition: anIceAddition [ 
	^ self newForPlain: anIceAddition
]

{ #category : 'visiting' }
RiMethodShapeCreatorVisitor >> visitModification: aModification [

	^ self newForPatchSequence: (RiTextDiffBuilder from: aModification oldDefinition sourceCode to: aModification definition sourceCode) buildPatchSequence
]

{ #category : 'visiting' }
RiMethodShapeCreatorVisitor >> visitMove: aMove [
	"A method that only moved is a bar of the move colour. One that changed too shows its added and removed lines over that colour."

	aMove hasContentChanges ifFalse: [ ^ self newForPlain: aMove ].
	^ self newForPatchSequence: (RiTextDiffBuilder from: aMove oldDefinition sourceCode to: aMove definition sourceCode) buildPatchSequence background: (aesthetics fillColorFor: aMove)
]

{ #category : 'visiting' }
RiMethodShapeCreatorVisitor >> visitMoveOrigin: aMoveOrigin [
	"The former place of a method is a small square: its lines are drawn at its new place."

	^ RSBox new
		  extent: self widthForMethod asPoint;
		  color: (aesthetics fillColorFor: aMoveOrigin);
		  yourself
]

{ #category : 'visiting' }
RiMethodShapeCreatorVisitor >> visitNoModification: aNoModification [
	"An unchanged method, shown when the setting asks for the unchanged members of a changed class, is a small empty square: its border comes from RiAestheticsModel>>#innerBorderFor:."

	^ RSBox new
		  noPaint;
		  extent: self widthForMethod asPoint;
		  yourself
]

{ #category : 'visiting' }
RiMethodShapeCreatorVisitor >> visitRemoval: anIceRemoval [ 
	^ self newForPlain: anIceRemoval
]

{ #category : 'visiting' }
RiMethodShapeCreatorVisitor >> visitRename: aRename [
	"A renamed method has the body it had under its old selector, so it is a bar of an unchanged method. Its purple border, from RiAestheticsModel>>#innerBorderFor:, tells that it was renamed."

	^ self newForPlain: aRename color: aesthetics colorForLineNoModification
]

{ #category : 'accessing' }
RiMethodShapeCreatorVisitor >> widthForMethod [
	^ aesthetics widthForMethod
]
