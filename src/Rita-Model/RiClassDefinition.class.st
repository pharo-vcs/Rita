"
I represent a class read by a backend in one version of a repository.

My contents is the class definition code.

See my superclasses for more information.
"
Class {
	#name : 'RiClassDefinition',
	#superclass : 'RiMethodContainerDefinition',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiClassDefinition >> accept: aVisitor [ 
	
	^ aVisitor visitClassDefinition: self
]

{ #category : 'accessing' }
RiClassDefinition >> basicName [
	^ name
]

{ #category : 'accessing' }
RiClassDefinition >> contents [

	^ self definition
]

{ #category : 'accessing' }
RiClassDefinition >> icon [
	^ self iconNamed: #class
]

{ #category : 'testing' }
RiClassDefinition >> isClassDefinition [
	
	^ true
]
