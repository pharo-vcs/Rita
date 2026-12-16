"
I am an abstract class that represents a sub-definition of either a `RiClassDefinition` or a `RiTraitDefinition`.

My instances only have meaning as elements of the container.

## Variables

### Instance variables

- **containerDefinition** (`RiMethodContainerDefinition`): the class or trait that has the property or the variable.
"
Class {
	#name : 'RiContainedDefinition',
	#superclass : 'RiCodeDefinition',
	#instVars : [
		'containerDefinition'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'testing' }
RiContainedDefinition class >> isAbstract [

	^ self == RiContainedDefinition
]

{ #category : 'comparing' }
RiContainedDefinition >> = anotherDefinition [
	"Answer whether the receiver and anObject represent the same object."

	^ super = anotherDefinition
		and: [ containerDefinition name = anotherDefinition containerIceDefinition name ]
]

{ #category : 'visiting' }
RiContainedDefinition >> accept: aVisitor [
	^ aVisitor visitContainedDefinition: self
]

{ #category : 'accessing' }
RiContainedDefinition >> containerIceDefinition [
	^ containerDefinition
]

{ #category : 'accessing' }
RiContainedDefinition >> containerIceDefinition: anObject [
	containerDefinition := anObject
]

{ #category : 'accessing' }
RiContainedDefinition >> contents [
	
	^ self subclassResponsibility
]

{ #category : 'patching' }
RiContainedDefinition >> entityInImage [
	"A property or a variable is browsed in its class."

	^ containerDefinition entityInImage
]

{ #category : 'comparing' }
RiContainedDefinition >> hash [
	"Answer an integer value that is related to the identity of the receiver."

	^ super hash bitXor: containerDefinition hash
]

{ #category : 'accessing' }
RiContainedDefinition >> icon [
	^ self iconNamed: #menuPin
]

{ #category : 'testing' }
RiContainedDefinition >> isLowImpactAppliedTo: anIcePropertyDefinition [ 
	^ false
]

{ #category : 'accessing' }
RiContainedDefinition >> language [

	^ containerDefinition language
]
