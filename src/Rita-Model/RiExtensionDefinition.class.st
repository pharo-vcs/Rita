"
I represent a container of method extensions read by a backend in one version of a repository.
The package containing this definition will have as many instances of myself as different classes are extended.

My contents is just an empty string as the extended class/trait is not defined in the package.

See my superclasses for more information.

## Variables

### Instance variables

- **packageName** (`String`): the name of the package that extends the class, not of the package that defines it.
"
Class {
	#name : 'RiExtensionDefinition',
	#superclass : 'RiMethodContainerDefinition',
	#instVars : [
		'packageName'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiExtensionDefinition class >> named: aString packageName: aName [
	^ self new
		name: aString;
		packageName: aName;
		yourself
]

{ #category : 'comparing' }
RiExtensionDefinition >> = otherExtension [
	^ self species = otherExtension species 
		and: [ self name = otherExtension name ]
]

{ #category : 'visiting' }
RiExtensionDefinition >> accept: aVisitor [

	^ aVisitor visitExtensionDefinition: self
]

{ #category : 'accessing' }
RiExtensionDefinition >> contents [
	^ ''
]

{ #category : 'comparing' }
RiExtensionDefinition >> hash [
	^ self name hash
]

{ #category : 'accessing' }
RiExtensionDefinition >> icon [
	^ self iconNamed: #group
]

{ #category : 'testing' }
RiExtensionDefinition >> isExtensionDefinition [
	
	^ true
]

{ #category : 'accessing' }
RiExtensionDefinition >> key [
	^ super key, ' (extension)'
]

{ #category : 'accessing' }
RiExtensionDefinition >> packageName [
	^ packageName
]

{ #category : 'accessing' }
RiExtensionDefinition >> packageName: anObject [
	packageName := anObject
]
