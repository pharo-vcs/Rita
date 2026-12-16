"
I represent the definition of an element of a repository, read by a backend in one version of it. My subclasses represent more concretely classes, traits, extensions, methods and files.

A backend creates my instances, for example `RiceMCDefinitionImporter` for Iceberg, and gives them to a `RiDiff`, in two trees of `RiNode`.

My main API is used to show myself in a diff or merge browser:

 - contents: textual value of the definition (e.g., the code of a class or a method, the contents of a file)
 - icon: the preferred icon to show this entity
 - accept: visitor API
 - is* to test which of my subclasses you're working with

I am also used for comparison to build diffs. See my definitions of equality along my subclasses.

## Variables

### Instance variables

- **name** (`String`): the name of the element, such as a class name or a selector. Empty for the root.
- **language** (`RiLanguage`): answers what depends on the language of my code. The neutral one when the backend gives none.
"
Class {
	#name : 'RiDefinition',
	#superclass : 'Object',
	#instVars : [
		'name',
		'language'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'testing' }
RiDefinition class >> isAbstract [

	^ self == RiDefinition
]

{ #category : 'instance creation' }
RiDefinition class >> named: aString [ 
	
	^ self new
		name: aString;
		yourself
]

{ #category : 'comparing' }
RiDefinition >> = anotherDefinition [

	^ self species = anotherDefinition species
		and: [ name = anotherDefinition name ]
]

{ #category : 'visiting' }
RiDefinition >> accept: aVisitor [
	
	self subclassResponsibility
]

{ #category : 'patching' }
RiDefinition >> browse [
	"Open a code browser on the version of the current image. Do nothing when there is none."

	self entityInImage ifNotNil: [ :entity | entity browse ]
]

{ #category : 'patching' }
RiDefinition >> canBeBrowsed [

	^ self entityInImage isNotNil
]

{ #category : 'accessing' }
RiDefinition >> contents [
	
	self subclassResponsibility
]

{ #category : 'patching' }
RiDefinition >> entityInImage [
	"Answer the package, the class or the method of the current image that has my name, whatever its version, or nil when there is none. By default I only exist in the repository, such as a file."

	^ nil
]

{ #category : 'comparing' }
RiDefinition >> hash [

	^ self name hash
]

{ #category : 'accessing' }
RiDefinition >> icon [
	
	self subclassResponsibility
]

{ #category : 'testing' }
RiDefinition >> isClassDefinition [
	
	^ false
]

{ #category : 'testing' }
RiDefinition >> isDirectoryDefinition [
	
	^ false
]

{ #category : 'testing' }
RiDefinition >> isExtensionDefinition [
	
	^ false
]

{ #category : 'testing' }
RiDefinition >> isFileDefinition [
	
	^ false
]

{ #category : 'testing' }
RiDefinition >> isMethodDefinition [
	
	^ false
]

{ #category : 'testing' }
RiDefinition >> isPackageDefinition [
	
	^ false
]

{ #category : 'patching' }
RiDefinition >> isPropertyDefinition [

	^ false
]

{ #category : 'testing' }
RiDefinition >> isRootDefinition [
	
	^ false
]

{ #category : 'testing' }
RiDefinition >> isTraitDefinition [
	
	^ false
]

{ #category : 'testing' }
RiDefinition >> isVariableDefinition [

	^ false
]

{ #category : 'accessing' }
RiDefinition >> key [
	
	^ name
]

{ #category : 'accessing' }
RiDefinition >> language [
	"Answer the language of my code, which answers what depends on it. The backend gives it."

	^ language ifNil: [ language := RiLanguage new ]
]

{ #category : 'accessing' }
RiDefinition >> language: aRiLanguage [

	language := aRiLanguage
]

{ #category : 'accessing' }
RiDefinition >> name [
	
	^ name
]

{ #category : 'accessing' }
RiDefinition >> name: aString [ 
	
	name := aString
]

{ #category : 'printing' }
RiDefinition >> printOn: aStream [
	"Append a sequence of characters to aStream that identify the receiver."

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: name;
		nextPut: $)
]
