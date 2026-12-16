"
I am the language of the definitions that Rita-Iceberg reads, which are all Pharo code. I parse the methods with `OCParser` to compare them without their format, and I look up the packages, classes and methods in the current image to browse them.

`RiceMCPackageImporter` gives me to the packages it creates, and `RiceMCDefinitionImporter` gives the language of the package to everything inside it.
"
Class {
	#name : 'RicePharoLanguage',
	#superclass : 'RiLanguage',
	#category : 'Rita-Iceberg-Changes',
	#package : 'Rita-Iceberg',
	#tag : 'Changes'
}

{ #category : 'private' }
RicePharoLanguage >> astOf: aMethodDefinition [

	^ OCParser parseMethod: aMethodDefinition sourceCode
]

{ #category : 'comparing' }
RicePharoLanguage >> bodyKeyOf: aMethodDefinition [
	"A renamed method keeps the number of its arguments and its formatted body. Answer nil when its body is empty or does not parse."

	| methodNode |
	methodNode := [ self astOf: aMethodDefinition ] on: Error do: [ ^ nil ].
	methodNode body statements ifEmpty: [ ^ nil ].
	^ methodNode arguments size -> methodNode body formattedCode
]

{ #category : 'image' }
RicePharoLanguage >> classInImageNamed: aString [

	^ self class environment classOrTraitNamed: aString
]

{ #category : 'accessing' }
RicePharoLanguage >> commentPropertyNames [

	^ #( comment commentStamp )
]

{ #category : 'testing' }
RicePharoLanguage >> isDefaultValue: aValue ofPropertyNamed: aPropertyName [

	aPropertyName = #superclassName ifTrue: [ ^ aValue = #Object ].
	aPropertyName = #type ifTrue: [ ^ aValue = #normal ].
	aPropertyName = #comment ifTrue: [ ^ aValue isEmptyOrNil ].
	(#( traitComposition classTraitComposition ) includes: aPropertyName) ifTrue: [ ^ aValue = '{}' ].
	^ false
]

{ #category : 'comparing' }
RicePharoLanguage >> isLowImpactChangeFrom: anOldMethodDefinition to: aNewMethodDefinition [
	"A change of format does not change the syntax tree."

	^ (super isLowImpactChangeFrom: anOldMethodDefinition to: aNewMethodDefinition) or: [ (self astOf: aNewMethodDefinition) = (self astOf: anOldMethodDefinition) ]
]

{ #category : 'testing' }
RicePharoLanguage >> isUnitTest: aMethodDefinition [

	^ aMethodDefinition name beginsWith: 'test'
]

{ #category : 'accessing' }
RicePharoLanguage >> lowImpactPropertyNames [

	^ #( category comment commentStamp timeStamp )
]

{ #category : 'image' }
RicePharoLanguage >> methodInImageFor: aMethodDefinition [

	^ (self classInImageNamed: aMethodDefinition className) ifNotNil: [ :class |
		  (aMethodDefinition classIsMeta ifTrue: [ class classSide ] ifFalse: [ class ]) compiledMethodAt: aMethodDefinition name asSymbol ifAbsent: [ nil ] ]
]

{ #category : 'image' }
RicePharoLanguage >> packageInImageNamed: aString [

	^ self packageOrganizer packageNamed: aString ifAbsent: [ nil ]
]
