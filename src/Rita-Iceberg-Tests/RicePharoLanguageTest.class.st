"
I check what depends on Pharo in a diff: the methods that are tests, the changes with a low impact, the renamed methods, the properties that are not shown, and the package, class or method of the current image that each definition finds to be browsed. The names are plain strings, as a backend can give them, and not only symbols.
"
Class {
	#name : 'RicePharoLanguageTest',
	#superclass : 'TestCase',
	#category : 'Rita-Iceberg-Tests-Diff',
	#package : 'Rita-Iceberg-Tests',
	#tag : 'Diff'
}

{ #category : 'helpers' }
RicePharoLanguageTest >> classNamed: aString [

	^ (RiClassDefinition named: aString)
		  language: RicePharoLanguage new;
		  yourself
]

{ #category : 'helpers' }
RicePharoLanguageTest >> methodNamed: aString inClassNamed: aClassName isMeta: aBoolean [

	^ (RiMethodDefinition
		   className: aClassName
		   classIsMeta: aBoolean
		   protocol: 'accessing'
		   name: aString
		   sourceCode: aString)
		  language: RicePharoLanguage new;
		  yourself
]

{ #category : 'helpers' }
RicePharoLanguageTest >> methodWithSource: aString [

	^ (self methodNamed: 'foo' inClassNamed: 'RiNode' isMeta: false)
		  sourceCode: aString;
		  yourself
]

{ #category : 'helpers' }
RicePharoLanguageTest >> packageNamed: aString [

	^ (RiPackageDefinition named: aString)
		  language: RicePharoLanguage new;
		  yourself
]

{ #category : 'tests' }
RicePharoLanguageTest >> testBodyKeyIgnoresTheSelectorAndTheFormat [

	| language |
	language := RicePharoLanguage new.
	self assert: (language bodyKeyOf: (self methodWithSource: 'foo: anObject ^ anObject + 1')) equals: (language bodyKeyOf: (self methodWithSource: 'bar: anObject

	^ anObject + 1')).
	self deny: (language bodyKeyOf: (self methodWithSource: 'foo ^ 1')) equals: (language bodyKeyOf: (self methodWithSource: 'foo ^ 2'))
]

{ #category : 'tests' }
RicePharoLanguageTest >> testChangeOfFormatHasALowImpact [

	| method |
	method := self methodWithSource: 'foo ^ 1 + 2'.
	self assert: ((self methodWithSource: 'foo

	^ 1 + 2') isLowImpactAppliedTo: method).
	self deny: ((self methodWithSource: 'foo ^ 1 + 3') isLowImpactAppliedTo: method)
]

{ #category : 'tests' }
RicePharoLanguageTest >> testClass [

	self assert: (self classNamed: 'RiNode') entityInImage identicalTo: RiNode.
	self deny: (self classNamed: 'RiClassThatDoesNotExist') canBeBrowsed
]

{ #category : 'tests' }
RicePharoLanguageTest >> testExtension [

	| extension |
	extension := (RiExtensionDefinition named: 'Object' packageName: 'Rita-Model')
		             language: RicePharoLanguage new;
		             yourself.
	self assert: extension entityInImage identicalTo: Object
]

{ #category : 'tests' }
RicePharoLanguageTest >> testGlobalThatIsNotAClass [

	self deny: (self classNamed: 'Transcript') canBeBrowsed
]

{ #category : 'tests' }
RicePharoLanguageTest >> testMethod [

	self assert: (self methodNamed: 'children' inClassNamed: 'RiNode' isMeta: false) entityInImage identicalTo: RiNode >> #children.
	self deny: (self methodNamed: 'methodThatDoesNotExist' inClassNamed: 'RiNode' isMeta: false) canBeBrowsed.
	self deny: (self methodNamed: 'children' inClassNamed: 'RiClassThatDoesNotExist' isMeta: false) canBeBrowsed
]

{ #category : 'tests' }
RicePharoLanguageTest >> testMethodOfTheClassSide [

	self assert: (self methodNamed: 'name:' inClassNamed: 'RiTagMark' isMeta: true) entityInImage identicalTo: RiTagMark class >> #name:.
	self deny: (self methodNamed: 'children' inClassNamed: 'RiNode' isMeta: true) canBeBrowsed
]

{ #category : 'tests' }
RicePharoLanguageTest >> testMethodWithoutBodyHasNoBodyKey [

	self assert: (RicePharoLanguage new bodyKeyOf: (self methodWithSource: 'foo')) isNil.
	self assert: (RicePharoLanguage new bodyKeyOf: (self methodWithSource: 'foo ^ (')) isNil
]

{ #category : 'tests' }
RicePharoLanguageTest >> testPackage [

	self assert: (self packageNamed: 'Rita-Model') entityInImage identicalTo: RiNode package.
	self deny: (self packageNamed: 'Rita-PackageThatDoesNotExist') canBeBrowsed
]

{ #category : 'tests' }
RicePharoLanguageTest >> testPropertiesWithADefaultValueAreNotShown [

	| class |
	class := self classNamed: 'Foo'.
	class propertyValues
		at: #superclassName put: #Object;
		at: #type put: #normal;
		at: #comment put: '';
		at: #traitComposition put: '{}';
		at: #category put: 'Bar'.
	self assertCollection: (class propertyDefinitions collect: [ :each | each name ]) hasSameElements: #( #category )
]

{ #category : 'tests' }
RicePharoLanguageTest >> testPropertyIsBrowsedInItsClass [

	| property |
	property := (RiPropertyDefinition named: 'comment')
		            containerIceDefinition: (self classNamed: 'RiNode');
		            yourself.
	self assert: property entityInImage identicalTo: RiNode
]

{ #category : 'tests' }
RicePharoLanguageTest >> testUnitTest [

	self assert: (self methodNamed: 'testFoo' inClassNamed: 'RiNode' isMeta: false) isUnitTest.
	self deny: (self methodNamed: 'foo' inClassNamed: 'RiNode' isMeta: false) isUnitTest
]
