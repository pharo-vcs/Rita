"
My subclasses implement a tree used for diffing and merging.
"
Class {
	#name : 'RiAbstractNode',
	#superclass : 'Object',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'testing' }
RiAbstractNode class >> isAbstract [

	^ self == RiAbstractNode
]

{ #category : 'visiting' }
RiAbstractNode >> accept: aVisitor [

	^ self subclassResponsibility
]

{ #category : 'adding' }
RiAbstractNode >> addTo: anotherNode [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiAbstractNode >> allChildren [
	"Answer a collection with my direct and indirect children."

	^ Array streamContents: [ :stream |
		self allChildrenDo: [ :each | stream nextPut: each ] ]
	

]

{ #category : 'accessing' }
RiAbstractNode >> allChildrenDo: aBlockClosure [
	"Evaluate aBlockClosure with my direct and indirect children."
	
	self childrenDo: [ :each |
		aBlockClosure value: each.
		each allChildrenDo: aBlockClosure ]
]

{ #category : 'accessing' }
RiAbstractNode >> allLeavesDo: aBlockClosure [
	"Evaluate aBlockClosure with all empty nodes, including self and all (direct and indirect) children."

	self isEmpty
		ifTrue: [ aBlockClosure value: self ]
		ifFalse: [ 
			self childrenDo: [ :each |
				each allLeavesDo: aBlockClosure ] ]
]

{ #category : 'enumerating' }
RiAbstractNode >> anySatisfy: aBlockClosure [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiAbstractNode >> children [
	"Answer the (direct) children of this node."

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
RiAbstractNode >> childrenDo: aBlockClosure [ 
	
	self children do: aBlockClosure
]

{ #category : 'enumerating' }
RiAbstractNode >> collect: aBlockClosure [
	"Collect the results of aBlockClosure on my value and the values of my children."

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
RiAbstractNode >> collectWithPath: aBlockClosure [

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
RiAbstractNode >> do: aBlockClosure [
	"Evaluate aBlockClosure on my value and the values of my children."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiAbstractNode >> firstNodeSuchThat: conditionBlock [ 
	
	^ self firstNodeSuchThat: conditionBlock ifNone: [ NotFound signalFor: conditionBlock ]
]

{ #category : 'enumerating' }
RiAbstractNode >> firstNodeSuchThat: foundBlock ifNone: noneBlock [

	^ self subclassResponsibility
]

{ #category : 'testing' }
RiAbstractNode >> hasChanges [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiAbstractNode >> includesKey: anObject [

	^ self subclassResponsibility
]

{ #category : 'testing' }
RiAbstractNode >> isEmpty [

	^ self subclassResponsibility
]

{ #category : 'testing' }
RiAbstractNode >> isEmptyNode [

	^ self subclassResponsibility
]

{ #category : 'testing' }
RiAbstractNode >> isNotEmpty [

	^ self isEmpty not
]

{ #category : 'enumerating' }
RiAbstractNode >> mergeWith: anotherNode onLeft: leftBlock onRight: rightBlock onMerge: mergeBlock [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiAbstractNode >> path [
	"Answer a RelativePath to the top parent."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiAbstractNode >> resolve: aRelativePath ifPresent: presentBlock ifAbsent: absentBlock [

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
RiAbstractNode >> select: aBlockClosure [

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
RiAbstractNode >> withAllChildrenDo: aBlockClosure [

	aBlockClosure value: self.
	self allChildrenDo: aBlockClosure
]
