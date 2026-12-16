"
I represent a variable of a `RiClassDefinition` or `RiTraitDefinition`.

Variables have a name, that identify them, and a type. They can be added and removed from the container.

## Variables

### Instance variables

- **variableType** (`Symbol`): the kind of variable, such as `instance` or `class`.
"
Class {
	#name : 'RiVariableDefinition',
	#superclass : 'RiContainedDefinition',
	#instVars : [
		'variableType'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'comparing' }
RiVariableDefinition >> = anObject [

	^ super = anObject and: [ variableType = anObject variableType ]
]

{ #category : 'visiting' }
RiVariableDefinition >> accept: aVisitor [
	^ aVisitor visitVariableDefinition: self
]

{ #category : 'accessing' }
RiVariableDefinition >> contents [
	
	^ 'Variable of type: ', self typeToShow
]

{ #category : 'comparing' }
RiVariableDefinition >> hash [

	^ super hash bitXor: variableType hash
]

{ #category : 'testing' }
RiVariableDefinition >> isVariableDefinition [

	^ true
]

{ #category : 'accessing' }
RiVariableDefinition >> key [

	^ '>Variable (' , self typeToShow , '): ' , name
]

{ #category : 'printing' }
RiVariableDefinition >> printOn: aStream [
	"Append a sequence of characters to aStream that identify the receiver."

	super printOn: aStream.
	aStream
		nextPut: $[;
		print: self typeToShow;
		nextPut: $]

]

{ #category : 'accessing' }
RiVariableDefinition >> typeToShow [

	^ variableType
]

{ #category : 'accessing' }
RiVariableDefinition >> variableType [
	"Answer the type of the variable, such as 'instance' or 'class'"

	^ variableType
]

{ #category : 'accessing' }
RiVariableDefinition >> variableType: aString [

	variableType := aString
]
