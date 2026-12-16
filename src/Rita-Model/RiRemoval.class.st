"
I am a removal in a tree. I contain the definition I'm removing. I know what is the icon for removal and how to calculate a conflict with other operations.
"
Class {
	#name : 'RiRemoval',
	#superclass : 'RiOperation',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiRemoval >> accept: aVisitor [
	
	^ aVisitor visitRemoval: self
]

{ #category : 'accessing' }
RiRemoval >> icon [

	^ self iconNamed: #changeRemove
]

{ #category : 'operations' }
RiRemoval >> inverse [

	^ RiAddition definition: definition
]

{ #category : 'testing' }
RiRemoval >> isRemoval [
	
	^ true
]

{ #category : 'accessing' }
RiRemoval >> newContents [

	^ ''
]
