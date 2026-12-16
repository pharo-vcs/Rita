"
I am a null object representing an empty node of a tree. I'm used together with IceNode.
"
Class {
	#name : 'RiEmptyNode',
	#superclass : 'RiAbstractNode',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiEmptyNode >> accept: aVisitor [
	
	^ aVisitor visitEmptyNode: self
]

{ #category : 'adding' }
RiEmptyNode >> addTo: anotherNode [ 
	"I'm empty, so I do not add myself to a tree."
]

{ #category : 'enumerating' }
RiEmptyNode >> anySatisfy: aBlockClosure [ 
	
	^ false
]

{ #category : 'accessing' }
RiEmptyNode >> children [
	
	^ #()
]

{ #category : 'enumerating' }
RiEmptyNode >> collect: aBlockClosure [ 

	^ self
]

{ #category : 'enumerating' }
RiEmptyNode >> collectWithPath: aBlockClosure [ 
	^ self
]

{ #category : 'enumerating' }
RiEmptyNode >> do: aBlock [
	"Do nothing"
]

{ #category : 'enumerating' }
RiEmptyNode >> firstNodeSuchThat: conditionBlock ifNone: noneBlock [
	
	^ (conditionBlock value: self)
		ifTrue: [ self ]
		ifFalse: noneBlock
]

{ #category : 'testing' }
RiEmptyNode >> hasChanges [
	
	^ false
]

{ #category : 'accessing' }
RiEmptyNode >> includesKey: aString [ 
	
	^ false
]

{ #category : 'testing' }
RiEmptyNode >> isEmpty [
	
	^ true
]

{ #category : 'testing' }
RiEmptyNode >> isEmptyNode [
	
	^ true
]

{ #category : 'enumerating' }
RiEmptyNode >> mergeWith: anotherNode onLeft: leftBlock onRight: rightBlock onMerge: mergeBlock [
	
	^ anotherNode collect: rightBlock
]

{ #category : 'accessing' }
RiEmptyNode >> path [

	^ RelativePath new
]

{ #category : 'accessing' }
RiEmptyNode >> resolve: aRelativePath ifPresent: presentBlock ifAbsent: absentBlock [ 
	^ absentBlock value
]

{ #category : 'enumerating' }
RiEmptyNode >> select: aBlockClosure [ 
	
	^ self
]
