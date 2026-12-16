"
I represent a trait read by a backend in one version of a repository.

My contents is the trait definition.

See my superclasses for more information.
"
Class {
	#name : 'RiTraitDefinition',
	#superclass : 'RiMethodContainerDefinition',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiTraitDefinition >> accept: aVisitor [
	
	^ aVisitor visitTraitDefinition: self
]

{ #category : 'accessing' }
RiTraitDefinition >> contents [

	^ self definition
]

{ #category : 'accessing' }
RiTraitDefinition >> icon [
	^ self iconNamed: #trait
]

{ #category : 'testing' }
RiTraitDefinition >> isTraitDefinition [

	^ true
]
