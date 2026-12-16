"
I am an IceDefinition representing the repository root. I contain all packages, directories and files of the repository. I'm not meant to be shown.

See my superclasses for more information.
"
Class {
	#name : 'RiRootDefinition',
	#superclass : 'RiDefinition',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiRootDefinition >> accept: aVisitor [
	"I am never shown, so no visitor has to know me."

	self shouldNotImplement
]

{ #category : 'initialization' }
RiRootDefinition >> initialize [
	super initialize.
	name := ''.
]

{ #category : 'testing' }
RiRootDefinition >> isRootDefinition [
	
	^ true
]
