"
I am an abstract class representing a non-code element read by a backend in one version of a repository.

My concrete subclasses represent directories and files.

See my superclasses for more information.

## Variables

### Instance variables

- **path** (`RelativePath`): where the file or the directory is in the repository.
- **fileReference** (`Object`): not used.
"
Class {
	#name : 'RiFileSystemDefinition',
	#superclass : 'RiDefinition',
	#instVars : [
		'path',
		'fileReference'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'testing' }
RiFileSystemDefinition class >> isAbstract [

	^ self == RiFileSystemDefinition
]

{ #category : 'instance creation' }
RiFileSystemDefinition class >> named: aString path: aPath [
	
	^ (self named: aString)
		path: aPath
		yourself
]

{ #category : 'testing' }
RiFileSystemDefinition >> canBrowseReferences [
	
	"We do not track file references..."
	^ false
]

{ #category : 'accessing' }
RiFileSystemDefinition >> fileReference [

	^ fileReference
]

{ #category : 'accessing' }
RiFileSystemDefinition >> fileReference: aFileReference [

	fileReference := aFileReference 
]

{ #category : 'testing' }
RiFileSystemDefinition >> isLowImpactAppliedTo: anIceFileDefinition [
	"May be arbitrary: We assume it doesn't affect behavior of code entities."

	^ true
]

{ #category : 'accessing' }
RiFileSystemDefinition >> path [
	^ path
]

{ #category : 'accessing' }
RiFileSystemDefinition >> path: anObject [
	path := anObject
]
