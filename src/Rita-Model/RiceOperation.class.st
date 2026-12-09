"
I represent a merge operation. I know how to install myself in the system, how to inverse myself and how to show the definitions I'm being applied to. Check my subclasses for more information.
"
Class {
	#name : 'RiceOperation',
	#superclass : 'Object',
	#instVars : [
		'definition'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiceOperation class >> definition: aDefinition [
	
	^ self new
		definition: aDefinition;
		yourself
]

{ #category : 'comparing' }
RiceOperation >> = anotherOperation [

	^ self species = anotherOperation species and: [ definition = anotherOperation definition ]
]

{ #category : 'visiting' }
RiceOperation >> accept: aVisitor [
	
	self subclassResponsibility
]

{ #category : 'private' }
RiceOperation >> browse [

	^ definition browse
]

{ #category : 'testing' }
RiceOperation >> canBeBrowsed [

	^ definition canBeBrowsed
]

{ #category : 'testing' }
RiceOperation >> canBrowseReferences [
	
	^ false
]

{ #category : 'accessing' }
RiceOperation >> contents [
	"Answer the contents of the entity as it currently exists in this operation: the new contents, or the removed contents for a removal"

	^ definition contents
]

{ #category : 'morphic-compatibility' }
RiceOperation >> contextClass [
	
	^ definition contextClass
]

{ #category : 'accessing' }
RiceOperation >> definition [
	^ definition
]

{ #category : 'accessing' }
RiceOperation >> definition: aDefinition [

	definition := aDefinition
]

{ #category : 'accessing' }
RiceOperation >> description [
	
	^ definition key
]

{ #category : 'testing' }
RiceOperation >> hasChanges [
	
	^ true
]

{ #category : 'comparing' }
RiceOperation >> hash [

	^ definition hash
]

{ #category : 'accessing' }
RiceOperation >> icon [
	
	self subclassResponsibility
]

{ #category : 'operations' }
RiceOperation >> inverse [

	self subclassResponsibility
]

{ #category : 'testing' }
RiceOperation >> isAddition [
	
	^ false
]

{ #category : 'testing' }
RiceOperation >> isConflict [
	^false.
]

{ #category : 'testing' }
RiceOperation >> isModification [
	
	^ false
]

{ #category : 'testing' }
RiceOperation >> isMove [
	"Answer whether I stand at the new place of an entity that moved or was renamed."

	^ false
]

{ #category : 'testing' }
RiceOperation >> isMoveOrigin [
	"Answer whether I stand at the former place of an entity that moved or was renamed."

	^ false
]

{ #category : 'testing' }
RiceOperation >> isNoModification [
	
	^ false
]

{ #category : 'testing' }
RiceOperation >> isOnlyLowImpact [
	^ false
]

{ #category : 'testing' }
RiceOperation >> isRemoval [
	
	^ false
]

{ #category : 'testing' }
RiceOperation >> isRename [

	^ false
]

{ #category : 'testing' }
RiceOperation >> isResolved [
	
	^ false
]

{ #category : 'accessing' }
RiceOperation >> key [
	
	^ definition key
]

{ #category : 'printing' }
RiceOperation >> moveDescription [
	"Answer where the entity of a move or a rename comes from or went to, or an empty string for the other operations."

	^ ''
]

{ #category : 'accessing' }
RiceOperation >> name [
	
	^ definition name
]

{ #category : 'accessing' }
RiceOperation >> newContents [

	self subclassResponsibility
]

{ #category : 'accessing' }
RiceOperation >> oldContents [

	^ definition contents
]

{ #category : 'accessing' }
RiceOperation >> preferredColor [

	"Use the default color"
	^ nil
]

{ #category : 'printing' }
RiceOperation >> printOn: aStream [
	"Append a sequence of characters to aStream that identify the receiver."

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: definition;
		nextPut: $)

]
