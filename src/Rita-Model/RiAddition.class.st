"
I am an addition in a tree. I contain the definition I'm adding. I know what is the icon for addition and how to calculate a conflict with other operations.
"
Class {
	#name : 'RiAddition',
	#superclass : 'RiOperation',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiAddition >> accept: aVisitor [
	
	^ aVisitor visitAddition: self
]

{ #category : 'accessing' }
RiAddition >> icon [
	
	^ self iconNamed: #changeAdd
]

{ #category : 'operations' }
RiAddition >> inverse [

	^ RiRemoval definition: definition
]

{ #category : 'testing' }
RiAddition >> isAddition [
	
	^ true
]

{ #category : 'accessing' }
RiAddition >> newContents [

	^ definition contents
]

{ #category : 'accessing' }
RiAddition >> oldContents [

	^ ''
]
