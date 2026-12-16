"
I am an abstract class representing a definition that is a container of methods. I.e., a class, a trait or an extension.

I have a name which is the name of the container I represent. I stand for both its instance side and its class side.

The backend gives me my properties, my variables and the text of my definition as plain values.

See my super/subclasses for more information.

## Variables

### Instance variables

- **propertyValues** (`OrderedDictionary of Symbol to Object`): the value of each property, such as the superclass name or the comment, in the order to show them.
- **variables** (`Collection of Association`): the name of each variable with its type, such as `instance` or `class`.
- **definition** (`String`): the text that defines the container, as shown to the user, or nil when the backend gives none.
"
Class {
	#name : 'RiMethodContainerDefinition',
	#superclass : 'RiCodeDefinition',
	#instVars : [
		'propertyValues',
		'variables',
		'definition'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'testing' }
RiMethodContainerDefinition class >> isAbstract [

	^ self == RiMethodContainerDefinition
]

{ #category : 'patching' }
RiMethodContainerDefinition >> allPropertyNames [
	"Answer the names of the properties of the container, in the order given by the backend"

	^ self propertyValues keys
]

{ #category : 'properties' }
RiMethodContainerDefinition >> childrenDefinitions [
	^ self propertyDefinitions, self variableDefinitions
]

{ #category : 'accessing' }
RiMethodContainerDefinition >> definition [
	"Answer the text that defines the container, as shown to the user. The backend gives it."

	^ definition ifNil: [ '' ]
]

{ #category : 'accessing' }
RiMethodContainerDefinition >> definition: aString [

	definition := aString
]

{ #category : 'patching' }
RiMethodContainerDefinition >> entityInImage [

	^ self language classInImageNamed: name
]

{ #category : 'testing' }
RiMethodContainerDefinition >> isLowImpactAppliedTo: anotherContainerDefinition [
	"The definitions are equal, ignoring their comments"

	^ self variables = anotherContainerDefinition variables and: [ self propertiesWithoutComment = anotherContainerDefinition propertiesWithoutComment ]
]

{ #category : 'properties' }
RiMethodContainerDefinition >> propertiesWithoutComment [

	^ self propertyValues associations reject: [ :each | self language commentPropertyNames includes: each key ]
]

{ #category : 'accessing' }
RiMethodContainerDefinition >> propertyValueAt: aPropertyName [

	^ self propertyValues at: aPropertyName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
RiMethodContainerDefinition >> propertyValues [
	"Answer an ordered dictionary of the properties of the container, such as its superclass name, its comment or its traits. The backend gives their values."

	^ propertyValues ifNil: [ propertyValues := OrderedDictionary new ]
]

{ #category : 'accessing' }
RiMethodContainerDefinition >> propertyValues: anOrderedDictionary [

	propertyValues := anOrderedDictionary
]

{ #category : 'patching' }
RiMethodContainerDefinition >> variableDefinitions [

	^ self variables collect: [ :each |
		  RiVariableDefinition new
			  name: each key;
			  variableType: each value;
			  containerIceDefinition: self;
			  yourself ]
]

{ #category : 'accessing' }
RiMethodContainerDefinition >> variables [
	"Answer the variables of the container as associations from the name of the variable to its type, such as 'instance' or 'class'"

	^ variables ifNil: [ variables := #(  ) ]
]

{ #category : 'accessing' }
RiMethodContainerDefinition >> variables: aCollectionOfAssociations [

	variables := aCollectionOfAssociations
]
