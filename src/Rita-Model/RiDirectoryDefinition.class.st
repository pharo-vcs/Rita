"
I represent a directory inside the iceberg repository. 

My contents is an empty string.

See my superclasses for more information.
"
Class {
	#name : 'RiDirectoryDefinition',
	#superclass : 'RiFileSystemDefinition',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiDirectoryDefinition >> accept: aVisitor [
	
	^ aVisitor visitDirectoryDefinition: self
]

{ #category : 'accessing' }
RiDirectoryDefinition >> contents [
	
	^ ''
]

{ #category : 'accessing' }
RiDirectoryDefinition >> icon [
	^ self iconNamed: #emptyPackage
]

{ #category : 'testing' }
RiDirectoryDefinition >> isDirectoryDefinition [
	
	^ true
]
