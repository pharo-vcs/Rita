"
I am the former place of an entity that moved or was renamed. My definition is the entity as it was there. My `#destination`, a `RiceMove` or a `RiceRename`, stands at its new place and holds its changes, so my node has no children.

Instance variables:
- destination: the `RiceMove` or `RiceRename` at the new place.
- destinationContainerName: the name of the container the entity went to, such as the package of a class or the class of a method.
"
Class {
	#name : 'RiceMoveOrigin',
	#superclass : 'RiceOperation',
	#instVars : [
		'destination',
		'destinationContainerName'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiceMoveOrigin >> accept: aVisitor [

	^ aVisitor visitMoveOrigin: self
]

{ #category : 'accessing' }
RiceMoveOrigin >> destination [

	^ destination
]

{ #category : 'accessing' }
RiceMoveOrigin >> destination: aMove [

	destination := aMove
]

{ #category : 'accessing' }
RiceMoveOrigin >> destinationContainerName [

	^ destinationContainerName
]

{ #category : 'accessing' }
RiceMoveOrigin >> destinationContainerName: aString [

	destinationContainerName := aString
]

{ #category : 'accessing' }
RiceMoveOrigin >> icon [

	^ self iconNamed: #back
]

{ #category : 'operations' }
RiceMoveOrigin >> inverse [

	^ RiceAddition definition: definition
]

{ #category : 'testing' }
RiceMoveOrigin >> isMoveOrigin [

	^ true
]

{ #category : 'printing' }
RiceMoveOrigin >> moveDescription [
	"Answer where the entity went, such as 'moved to Rita-Iceberg' or 'renamed to #uno'."

	^ String streamContents: [ :stream |
		  destination isRename
			  ifTrue: [
				  stream
					  nextPutAll: 'renamed to ';
					  nextPutAll: destination definition name.
				  destinationContainerName = destination originContainerName ifFalse: [
					  stream
						  nextPutAll: ' in ';
						  nextPutAll: destinationContainerName ] ]
			  ifFalse: [
				  stream
					  nextPutAll: 'moved to ';
					  nextPutAll: destinationContainerName ] ]
]

{ #category : 'accessing' }
RiceMoveOrigin >> newContents [

	^ ''
]
