"
I check the answers of the definitions whose backend gives no language: they must hold for any language, and need no parser nor any entity of the image.
"
Class {
	#name : 'RiLanguageTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
RiLanguageTest >> methodWithSource: aString [

	^ RiMethodDefinition
		  className: 'RiNode'
		  classIsMeta: false
		  protocol: 'accessing'
		  name: 'children'
		  sourceCode: aString
]

{ #category : 'tests' }
RiLanguageTest >> testContainedDefinitionHasTheLanguageOfItsContainer [

	| class property |
	class := RiClassDefinition named: 'Foo'.
	property := (RiPropertyDefinition named: 'comment')
		            containerIceDefinition: class;
		            yourself.
	self assert: property language identicalTo: class language
]

{ #category : 'tests' }
RiLanguageTest >> testLowImpactOfAClassIgnoresItsComment [

	{
		RiClassDefinition.
		RiTraitDefinition.
		RiExtensionDefinition } do: [ :definitionClass |
			| old commented changed |
			old := definitionClass named: 'Foo'.
			commented := definitionClass named: 'Foo'.
			commented propertyValues at: #comment put: 'I am documented'.
			changed := definitionClass named: 'Foo'.
			changed propertyValues at: #superclassName put: 'Bar'.
			self assert: (commented isLowImpactAppliedTo: old).
			self deny: (changed isLowImpactAppliedTo: old) ]
]

{ #category : 'tests' }
RiLanguageTest >> testLowImpactOfAMethodNeedsTheSameSource [

	self assert: ((self methodWithSource: 'int price() { return 1; }') isLowImpactAppliedTo: (self methodWithSource: 'int price() { return 1; }')).
	self deny: ((self methodWithSource: 'int price() { return 1; }') isLowImpactAppliedTo: (self methodWithSource: 'int price() {  return 1; }'))
]

{ #category : 'tests' }
RiLanguageTest >> testNothingIsInTheImage [

	self deny: (RiPackageDefinition named: 'Rita-Model') canBeBrowsed.
	self deny: (RiClassDefinition named: 'RiNode') canBeBrowsed.
	self deny: (self methodWithSource: 'children') canBeBrowsed.
	self deny: (RiFileDefinition named: 'README.md' path: (RelativePath withAll: #( 'README.md' ))) canBeBrowsed.
	self deny: RiRootDefinition new canBeBrowsed
]

{ #category : 'tests' }
RiLanguageTest >> testPropertyWithoutValueIsNotShown [

	| class |
	class := RiClassDefinition named: 'Foo'.
	class propertyValues
		at: #comment put: nil;
		at: #superclassName put: 'Object'.
	self assertCollection: (class propertyDefinitions collect: [ :each | each name ]) hasSameElements: #( #superclassName )
]
