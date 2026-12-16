"
Represents a mark of a RiElement.

## Variables

### Instance variables

- **element** (`RiElement`): the element I mark, set by `RiElement>>#addMark:`.
"
Class {
	#name : 'RiMark',
	#superclass : 'Object',
	#instVars : [
		'element'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'testing' }
RiMark class >> isAbstract [

	^ self == RiMark
]

{ #category : 'visiting' }
RiMark >> accept: aVisitor [
	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiMark >> description [
	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiMark >> element [
	^ element
]

{ #category : 'accessing' }
RiMark >> element: anObject [
	element := anObject
]

{ #category : 'testing' }
RiMark >> isBranchMark [
	^ false
]

{ #category : 'testing' }
RiMark >> isCurrentVersionMark [
	"Answer whether I mark the version that is in the image or in the working directory."

	^ false
]

{ #category : 'testing' }
RiMark >> isTagMark [
	^ false
]
