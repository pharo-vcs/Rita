"
I am the former place of an entity that moved or was renamed. My definition is the entity as it was there. My `#destination`, a `RiMove` or a `RiRename`, stands at its new place and holds its changes, so my node has no children.

Instance variables:
- destination: the `RiMove` or `RiRename` at the new place.
- destinationContainerName: the name of the container the entity went to, such as the package of a class or the class of a method.
"
Class {
	#name : 'RiMoveOrigin',
	#superclass : 'RiOperation',
	#instVars : [
		'destination',
		'destinationContainerName'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiMoveOrigin >> accept: aVisitor [

	^ aVisitor visitMoveOrigin: self
]

{ #category : 'accessing' }
RiMoveOrigin >> destination [

	^ destination
]

{ #category : 'accessing' }
RiMoveOrigin >> destination: aMove [

	destination := aMove
]

{ #category : 'accessing' }
RiMoveOrigin >> destinationContainerName [

	^ destinationContainerName
]

{ #category : 'accessing' }
RiMoveOrigin >> destinationContainerName: aString [

	destinationContainerName := aString
]

{ #category : 'accessing' }
RiMoveOrigin >> icon [

	^ self iconNamed: #back
]

{ #category : 'operations' }
RiMoveOrigin >> inverse [

	^ RiAddition definition: definition
]

{ #category : 'testing' }
RiMoveOrigin >> isMoveOrigin [

	^ true
]

{ #category : 'printing' }
RiMoveOrigin >> moveDescription [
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
RiMoveOrigin >> newContents [

	^ ''
]
