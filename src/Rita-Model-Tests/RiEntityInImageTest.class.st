"
I check which package, class or method of the current image each kind of definition finds, to browse it from a diff. The names are plain strings, as a backend can give them, and not only symbols.
"
Class {
	#name : 'RiEntityInImageTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
RiEntityInImageTest >> methodNamed: aString inClassNamed: aClassName isMeta: aBoolean [

	^ RiMethodDefinition
		  className: aClassName
		  classIsMeta: aBoolean
		  protocol: 'accessing'
		  name: aString
		  sourceCode: aString
]

{ #category : 'tests' }
RiEntityInImageTest >> testClass [

	self assert: (RiClassDefinition named: 'RiNode' copy) entityInImage identicalTo: RiNode.
	self deny: (RiClassDefinition named: 'RiClassThatDoesNotExist') canBeBrowsed
]

{ #category : 'tests' }
RiEntityInImageTest >> testExtension [

	self assert: (RiExtensionDefinition named: 'Object' packageName: 'Rita-Model') entityInImage identicalTo: Object
]

{ #category : 'tests' }
RiEntityInImageTest >> testFileIsNotInTheImage [

	self deny: (RiFileDefinition named: 'README.md' path: (RelativePath withAll: #( 'README.md' ))) canBeBrowsed.
	self deny: RiRootDefinition new canBeBrowsed
]

{ #category : 'tests' }
RiEntityInImageTest >> testGlobalThatIsNotAClass [

	self deny: (RiClassDefinition named: 'Transcript') canBeBrowsed
]

{ #category : 'tests' }
RiEntityInImageTest >> testMethod [

	self assert: (self methodNamed: 'children' inClassNamed: 'RiNode' isMeta: false) entityInImage identicalTo: RiNode >> #children.
	self deny: (self methodNamed: 'methodThatDoesNotExist' inClassNamed: 'RiNode' isMeta: false) canBeBrowsed.
	self deny: (self methodNamed: 'children' inClassNamed: 'RiClassThatDoesNotExist' isMeta: false) canBeBrowsed
]

{ #category : 'tests' }
RiEntityInImageTest >> testMethodOfTheClassSide [

	self assert: (self methodNamed: 'name:' inClassNamed: 'RiTagMark' isMeta: true) entityInImage identicalTo: RiTagMark class >> #name:.
	self deny: (self methodNamed: 'children' inClassNamed: 'RiNode' isMeta: true) canBeBrowsed
]

{ #category : 'tests' }
RiEntityInImageTest >> testPackage [

	self assert: (RiPackageDefinition named: 'Rita-Model') entityInImage identicalTo: RiNode package.
	self deny: (RiPackageDefinition named: 'Rita-PackageThatDoesNotExist') canBeBrowsed
]

{ #category : 'tests' }
RiEntityInImageTest >> testPropertyIsBrowsedInItsClass [

	| property |
	property := (RiPropertyDefinition named: 'comment')
		            containerIceDefinition: (RiClassDefinition named: 'RiNode');
		            yourself.
	self assert: property entityInImage identicalTo: RiNode
]
