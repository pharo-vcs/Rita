"
I represent a property of a `RiClassDefinition` or `RiTraitDefinition`. For example, the comment.

A property has a name and a value, and only its value can change. Properties cann't be removed from the container.

## Variables

### Instance variables

- **propertyValue** (`Object`): the value of the property, read from the container when first asked. Its type depends on the property.
"
Class {
	#name : 'RiPropertyDefinition',
	#superclass : 'RiContainedDefinition',
	#instVars : [
		'propertyValue'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'comparing' }
RiPropertyDefinition >> = anObject [
	"Answer whether the receiver and anObject represent the same object."

	^ super = anObject and: [ self propertyValue = anObject propertyValue ]
]

{ #category : 'visiting' }
RiPropertyDefinition >> accept: aVisitor [
	^ aVisitor visitPropertyDefinition: self
]

{ #category : 'accessing' }
RiPropertyDefinition >> contents [
	^ self propertyValue asString
]

{ #category : 'comparing' }
RiPropertyDefinition >> hash [
	"Answer an integer value that is related to the identity of the receiver."

	^ super hash bitXor: self propertyValue hash
]

{ #category : 'testing' }
RiPropertyDefinition >> isDefaultValue [
	name = #superclassName ifTrue: [ 
		^ self propertyValue = #Object ].

	name = #type ifTrue: [
		^ self propertyValue = #normal ].

	name = #comment ifTrue: [ 
		^ self propertyValue isNil or: [ self propertyValue isEmpty ] ].

	(#(traitComposition classTraitComposition) includes: name) ifTrue: [ 
		^ self propertyValue = '{}' ].
	
	^ false
]

{ #category : 'testing' }
RiPropertyDefinition >> isLowImpactAppliedTo: anIcePropertyDefinition [ 
	^ #(category comment commentStamp timeStamp) includes: self propertyName
]

{ #category : 'patching' }
RiPropertyDefinition >> isPropertyDefinition [

	^ true
]

{ #category : 'accessing' }
RiPropertyDefinition >> key [
	^ '>Property: ', name
]

{ #category : 'accessing' }
RiPropertyDefinition >> propertyName [
	^ name
]

{ #category : 'accessing' }
RiPropertyDefinition >> propertyValue [

	^ propertyValue ifNil: [ propertyValue := containerDefinition propertyValueAt: name ]
]
