"
I visit a `RiDefinition` and answer its icon, from the icons of Pharo or, for the properties and variables of a class, a badge drawn by `RiAestheticsModel`. Use me through `RiAestheticsModel>>#iconForDefinition:`.

A new kind of definition needs a method here and in `RiDetailedPopupHackyVisitor`.

## Variables

### Instance variables

- **aesthetics** (`RiAestheticsModel`): draws the badges of the properties and variables.
"
Class {
	#name : 'RiDefinitionIconVisitor',
	#superclass : 'Object',
	#instVars : [
		'aesthetics'
	],
	#category : 'Rita-Roassal3-Aesthetics',
	#package : 'Rita-Roassal3',
	#tag : 'Aesthetics'
}

{ #category : 'instance creation' }
RiDefinitionIconVisitor class >> newForAesthetics: aRiAestheticsModel [
	^ self basicNew
		initializeForAesthetics: aRiAestheticsModel;
		yourself
]

{ #category : 'initialization' }
RiDefinitionIconVisitor >> initializeForAesthetics: aRiAestheticsModel [ 
	self initialize.
	aesthetics := aRiAestheticsModel.

]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitClassDefinition: anIceClassDefinition [
	^ self iconNamed: #class
]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitDirectoryDefinition: d [
	^ self iconNamed: #emptyPackage
]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitExtensionDefinition: anIceExtensionDefinition [
	^ self iconNamed: #group
]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitFileNode: anIceFileDefinition [
	^ self iconNamed: #book
]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitMethodNode: anIceMethodDefinition [
	^ self iconNamed: #tinyMenu
]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitPackage: anIcePackageDefinition [
	^ self iconNamed: #package
]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitPropertyDefinition: anIcePropertyDefinition [ 
	^ aesthetics iconForClassPropertyDefinition: anIcePropertyDefinition
]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitTraitDefinition: anIceTraitDefinition [
	^ self iconNamed: #trait
]

{ #category : 'visiting' }
RiDefinitionIconVisitor >> visitVariableDefinition: anIceVariableDefinition [
	^ aesthetics iconForClassVariableDefinition: anIceVariableDefinition
]
