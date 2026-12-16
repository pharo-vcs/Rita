"
I represent a package inside the iceberg repository. How I am built depends on the repository format (e.g., tonel or filetree).

My contents are the tags defined in the package.

See my superclasses for more information.
"
Class {
	#name : 'RiPackageDefinition',
	#superclass : 'RiDefinition',
	#instVars : [
		'package',
		'categories',
		'path'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiPackageDefinition >> accept: aVisitor [
	
	^ aVisitor visitPackage: self
]

{ #category : 'testing' }
RiPackageDefinition >> canBrowseReferences [
	
	^ false
]

{ #category : 'accessing' }
RiPackageDefinition >> categories [
	^ categories
]

{ #category : 'accessing' }
RiPackageDefinition >> categories: aCollection [

	categories := aCollection
]

{ #category : 'accessing' }
RiPackageDefinition >> contents [
	
	^ String streamContents: [ :stream |
		stream nextPutAll:	'Package tags: '.
		categories do: [ :elem | 
			stream nextPutAll: String crlf;
				nextPutAll: String tab;
				nextPutAll: elem.
	]]
]

{ #category : 'patching' }
RiPackageDefinition >> entityInImage [

	^ self packageOrganizer packageNamed: name ifAbsent: [ nil ]
]

{ #category : 'accessing' }
RiPackageDefinition >> icon [
	^ self iconNamed: #package
]

{ #category : 'initialization' }
RiPackageDefinition >> initialize [

	super initialize.
	categories := #()
]

{ #category : 'testing' }
RiPackageDefinition >> isPackageDefinition [
	
	^ true
]

{ #category : 'accessing' }
RiPackageDefinition >> package [
	
	^ package
]

{ #category : 'accessing' }
RiPackageDefinition >> path [
	^ path
]

{ #category : 'accessing' }
RiPackageDefinition >> path: aRelativePath [ 
	
	path := aRelativePath
]
