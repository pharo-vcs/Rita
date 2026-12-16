"
I represent a method read by a backend in one version of a repository.

My contents is the code of the method.

See my superclasses for more information.

## Variables

### Instance variables

- **className** (`Symbol`): the name of the class or trait of the method, the same for both sides.
- **classIsMeta** (`Boolean`): whether the method is on the class side.
- **protocol** (`Symbol`): the protocol of the method.
- **sourceCode** (`String`): the source of the method, with its selector.
"
Class {
	#name : 'RiMethodDefinition',
	#superclass : 'RiCodeDefinition',
	#instVars : [
		'className',
		'classIsMeta',
		'protocol',
		'sourceCode'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiMethodDefinition class >> className: aClassName classIsMeta: classIsMeta protocol: protocol name: aString sourceCode: source [

	^ (self named: aString)
		className: aClassName;
		classIsMeta: classIsMeta;
		protocol: protocol;
		sourceCode: source;
		yourself
]

{ #category : 'comparing' }
RiMethodDefinition >> = anotherDefinition [
	"A method can be equal and belong to another class (and be in the other side). 
	 And yes, even if this usually should not happen, it happens (and not always is incorrect)"
	^ super = anotherDefinition 
		and: [ self className = anotherDefinition className 
		and: [ self classIsMeta = anotherDefinition classIsMeta ] ]
]

{ #category : 'visiting' }
RiMethodDefinition >> accept: aVisitor [
	
	^ aVisitor visitMethodNode: self
]

{ #category : 'morphic-compatibility' }
RiMethodDefinition >> actualClass [

	^ self contextClass
]

{ #category : 'accessing' }
RiMethodDefinition >> ast [

	^ OCParser parseMethod: sourceCode
]

{ #category : 'testing' }
RiMethodDefinition >> canBrowseReferences [
	
	^ false
]

{ #category : 'accessing' }
RiMethodDefinition >> classIsMeta [
	^ classIsMeta
]

{ #category : 'accessing' }
RiMethodDefinition >> classIsMeta: anObject [
	classIsMeta := anObject
]

{ #category : 'accessing' }
RiMethodDefinition >> className [

	^ className
]

{ #category : 'accessing' }
RiMethodDefinition >> className: anObject [
	className := anObject
]

{ #category : 'accessing' }
RiMethodDefinition >> contents [

	^ '"', self protocol, '"
', sourceCode
]

{ #category : 'morphic-compatibility' }
RiMethodDefinition >> contextClass [
	
	| class |
	class := Smalltalk globals at: self className ifAbsent: [ ^ nil ].
	self classIsMeta ifTrue: [ class := class classSide ].
	^ class
]

{ #category : 'patching' }
RiMethodDefinition >> entityInImage [

	^ (self class environment classOrTraitNamed: className) ifNotNil: [ :class | (classIsMeta ifTrue: [ class classSide ] ifFalse: [ class ]) compiledMethodAt: name asSymbol ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
RiMethodDefinition >> icon [
	
	^ self iconNamed: #changeUpdate
]

{ #category : 'morphic-compatibility' }
RiMethodDefinition >> isLoadable [

	^ self contextClass isNotNil
]

{ #category : 'testing' }
RiMethodDefinition >> isLowImpactAppliedTo: anotherIceMethodDefinition [
	^ sourceCode = anotherIceMethodDefinition sourceCode
		or: [ self ast = anotherIceMethodDefinition ast ]
]

{ #category : 'testing' }
RiMethodDefinition >> isMethodDefinition [
	
	^ true
]

{ #category : 'testing' }
RiMethodDefinition >> isUnitTest [

	^ self name beginsWith: 'test'
]

{ #category : 'accessing' }
RiMethodDefinition >> key [
	^ self classIsMeta
		ifTrue: [ 'Method (class): ', name ]
		ifFalse: [ 'Method (inst): ', name ]
]

{ #category : 'accessing' }
RiMethodDefinition >> ownerName [
	
	^ className
]

{ #category : 'accessing' }
RiMethodDefinition >> protocol [
	^ protocol
]

{ #category : 'accessing' }
RiMethodDefinition >> protocol: anObject [
	protocol := anObject
]

{ #category : 'accessing' }
RiMethodDefinition >> selector [
	
	^ name
]

{ #category : 'accessing' }
RiMethodDefinition >> sourceCode [

	^ sourceCode
]

{ #category : 'accessing' }
RiMethodDefinition >> sourceCode: aString [

	sourceCode := aString
]
