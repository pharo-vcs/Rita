"
I am a no modification in a tree. I am useful to represent a container (that did not change) containing elements that did change. I contain the definition I represent to be able to show it. I delegate the icon to my definition and I know how to calculate a conflict with other operations.
"
Class {
	#name : 'RiNoModification',
	#superclass : 'RiOperation',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiNoModification >> accept: aVisitor [
	
	^ aVisitor visitNoModification: self
]

{ #category : 'testing' }
RiNoModification >> hasChanges [
	
	^ false
]

{ #category : 'accessing' }
RiNoModification >> icon [

	^ definition icon
]

{ #category : 'operations' }
RiNoModification >> inverse [

	^ self
]

{ #category : 'testing' }
RiNoModification >> isNoModification [
	
	^ true
]

{ #category : 'accessing' }
RiNoModification >> newContents [

	^ definition contents
]
