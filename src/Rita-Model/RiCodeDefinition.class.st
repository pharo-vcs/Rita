"
I am an IceDefinition that have some source code in my contents.

See my sub/superclasses for more information.
"
Class {
	#name : 'RiCodeDefinition',
	#superclass : 'RiDefinition',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'testing' }
RiCodeDefinition class >> isAbstract [

	^ self == RiCodeDefinition
]

{ #category : 'instance creation' }
RiCodeDefinition class >> named: aName source: aString [
	
	^ (super named: aName)
		source: aString;
		yourself
]

{ #category : 'comparing' }
RiCodeDefinition >> = anotherDefinition [

	^ super = anotherDefinition
		and: [ self contents = anotherDefinition contents ]
]

{ #category : 'properties' }
RiCodeDefinition >> allPropertyNames [
	^ #()
]

{ #category : 'properties' }
RiCodeDefinition >> childrenDefinitions [
	^ self propertyDefinitions
]

{ #category : 'comparing' }
RiCodeDefinition >> hash [
	^ super hash bitXor: self contents hash
]

{ #category : 'properties' }
RiCodeDefinition >> propertyDefinitions [
	^ self allPropertyNames
		collect: [ :each | 
			RiPropertyDefinition new
				name: each;
				containerIceDefinition: self;
				yourself.
			 ]
		thenReject: [ :each |
			each isDefaultValue ].

]
