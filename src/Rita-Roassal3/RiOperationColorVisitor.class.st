"
I visit a `RiOperation`, such as an addition or a rename, and answer its colour. Use me through `RiAestheticsModel>>#fillColorFor:`.

The former place of a moved entity has the gray of unchanged elements, because the change is drawn at its new place.

## Variables

### Instance variables

- **aesthetics** (`RiAestheticsModel`): gives the colours.
"
Class {
	#name : 'RiOperationColorVisitor',
	#superclass : 'Object',
	#instVars : [
		'aesthetics'
	],
	#category : 'Rita-Roassal3-Aesthetics',
	#package : 'Rita-Roassal3',
	#tag : 'Aesthetics'
}

{ #category : 'instance creation' }
RiOperationColorVisitor class >> newForAesthetics: aRiAestheticsModel [
	^ self basicNew
		initializeForAesthetics: aRiAestheticsModel;
		yourself
]

{ #category : 'initialization' }
RiOperationColorVisitor >> initializeForAesthetics: aRiAestheticsModel [ 
	self initialize.
	aesthetics := aRiAestheticsModel.

]

{ #category : 'visiting' }
RiOperationColorVisitor >> visitAddition: anIceAddition [ 
	^ aesthetics colorForLineInsert
]

{ #category : 'visiting' }
RiOperationColorVisitor >> visitModification: anIceModification [ 
	^ aesthetics colorForLineModification
]

{ #category : 'visiting' }
RiOperationColorVisitor >> visitMove: aMove [

	^ aesthetics colorForLineMove
]

{ #category : 'visiting' }
RiOperationColorVisitor >> visitMoveOrigin: aMoveOrigin [

	^ aesthetics colorForLineNoModification
]

{ #category : 'visiting' }
RiOperationColorVisitor >> visitNoModification: anIceNoModification [
	^ aesthetics colorForLineNoModification
]

{ #category : 'visiting' }
RiOperationColorVisitor >> visitRemoval: anIceRemoval [
	^ aesthetics colorForLineRemove
]

{ #category : 'visiting' }
RiOperationColorVisitor >> visitRename: aRename [

	^ aesthetics colorForLineRename
]
