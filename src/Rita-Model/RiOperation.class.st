"
I represent a merge operation. I know how to install myself in the system, how to inverse myself and how to show the definitions I'm being applied to. Check my subclasses for more information.
"
Class {
	#name : 'RiOperation',
	#superclass : 'Object',
	#instVars : [
		'definition'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiOperation class >> definition: aDefinition [
	
	^ self new
		definition: aDefinition;
		yourself
]

{ #category : 'testing' }
RiOperation class >> isAbstract [

	^ self == RiOperation
]

{ #category : 'comparing' }
RiOperation >> = anotherOperation [

	^ self species = anotherOperation species and: [ definition = anotherOperation definition ]
]

{ #category : 'visiting' }
RiOperation >> accept: aVisitor [
	
	self subclassResponsibility
]

{ #category : 'private' }
RiOperation >> browse [

	^ definition browse
]

{ #category : 'testing' }
RiOperation >> canBeBrowsed [

	^ definition canBeBrowsed
]

{ #category : 'testing' }
RiOperation >> canBrowseReferences [
	
	^ false
]

{ #category : 'accessing' }
RiOperation >> contents [
	"Answer the contents of the entity as it currently exists in this operation: the new contents, or the removed contents for a removal"

	^ definition contents
]

{ #category : 'morphic-compatibility' }
RiOperation >> contextClass [
	
	^ definition contextClass
]

{ #category : 'accessing' }
RiOperation >> definition [
	^ definition
]

{ #category : 'accessing' }
RiOperation >> definition: aDefinition [

	definition := aDefinition
]

{ #category : 'accessing' }
RiOperation >> description [
	
	^ definition key
]

{ #category : 'testing' }
RiOperation >> hasChanges [
	
	^ true
]

{ #category : 'comparing' }
RiOperation >> hash [

	^ definition hash
]

{ #category : 'accessing' }
RiOperation >> icon [
	
	self subclassResponsibility
]

{ #category : 'operations' }
RiOperation >> inverse [

	self subclassResponsibility
]

{ #category : 'testing' }
RiOperation >> isAddition [
	
	^ false
]

{ #category : 'testing' }
RiOperation >> isConflict [
	^false.
]

{ #category : 'testing' }
RiOperation >> isModification [
	
	^ false
]

{ #category : 'testing' }
RiOperation >> isMove [
	"Answer whether I stand at the new place of an entity that moved or was renamed."

	^ false
]

{ #category : 'testing' }
RiOperation >> isMoveOrigin [
	"Answer whether I stand at the former place of an entity that moved or was renamed."

	^ false
]

{ #category : 'testing' }
RiOperation >> isNoModification [
	
	^ false
]

{ #category : 'testing' }
RiOperation >> isOnlyLowImpact [
	^ false
]

{ #category : 'testing' }
RiOperation >> isRemoval [
	
	^ false
]

{ #category : 'testing' }
RiOperation >> isRename [

	^ false
]

{ #category : 'testing' }
RiOperation >> isResolved [
	
	^ false
]

{ #category : 'accessing' }
RiOperation >> key [
	
	^ definition key
]

{ #category : 'printing' }
RiOperation >> moveDescription [
	"Answer where the entity of a move or a rename comes from or went to, or an empty string for the other operations."

	^ ''
]

{ #category : 'accessing' }
RiOperation >> name [
	
	^ definition name
]

{ #category : 'accessing' }
RiOperation >> newContents [

	self subclassResponsibility
]

{ #category : 'accessing' }
RiOperation >> oldContents [

	^ definition contents
]

{ #category : 'accessing' }
RiOperation >> preferredColor [

	"Use the default color"
	^ nil
]

{ #category : 'printing' }
RiOperation >> printOn: aStream [
	"Append a sequence of characters to aStream that identify the receiver."

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: definition;
		nextPut: $)

]
