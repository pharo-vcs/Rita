"
I visit a `RiceOperation`, such as an addition or a rename, and answer its colour. Use me through `RiAestheticsModel>>#fillColorFor:`.

The former place of a moved entity has the gray of unchanged elements, because the change is drawn at its new place.

## Variables

### Instance variables

- **aesthetics** (`RiAestheticsModel`): gives the colours.
"
Class {
	#name : 'RiIceOperationColorVisitor',
	#superclass : 'Object',
	#instVars : [
		'aesthetics'
	],
	#category : 'Rita-Roassal3-Aesthetics',
	#package : 'Rita-Roassal3',
	#tag : 'Aesthetics'
}

{ #category : 'instance creation' }
RiIceOperationColorVisitor class >> newForAesthetics: aRiAestheticsModel [
	^ self basicNew
		initializeForAesthetics: aRiAestheticsModel;
		yourself
]

{ #category : 'initialization' }
RiIceOperationColorVisitor >> initializeForAesthetics: aRiAestheticsModel [ 
	self initialize.
	aesthetics := aRiAestheticsModel.

]

{ #category : 'visiting' }
RiIceOperationColorVisitor >> visitAddition: anIceAddition [ 
	^ aesthetics colorForLineInsert
]

{ #category : 'visiting' }
RiIceOperationColorVisitor >> visitModification: anIceModification [ 
	^ aesthetics colorForLineModification
]

{ #category : 'visiting' }
RiIceOperationColorVisitor >> visitMove: aMove [

	^ aesthetics colorForLineMove
]

{ #category : 'visiting' }
RiIceOperationColorVisitor >> visitMoveOrigin: aMoveOrigin [

	^ aesthetics colorForLineNoModification
]

{ #category : 'visiting' }
RiIceOperationColorVisitor >> visitNoModification: anIceNoModification [
	^ aesthetics colorForLineNoModification
]

{ #category : 'visiting' }
RiIceOperationColorVisitor >> visitRemoval: anIceRemoval [
	^ aesthetics colorForLineRemove
]

{ #category : 'visiting' }
RiIceOperationColorVisitor >> visitRename: aRename [

	^ aesthetics colorForLineRename
]
