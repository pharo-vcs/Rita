"
I check which package, class or method of the current image each kind of definition finds, to browse it from a diff. The names are plain strings, as a backend can give them, and not only symbols.
"
Class {
	#name : 'RiceEntityInImageTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
RiceEntityInImageTest >> methodNamed: aString inClassNamed: aClassName isMeta: aBoolean [

	^ RiceMethodDefinition
		  className: aClassName
		  classIsMeta: aBoolean
		  protocol: 'accessing'
		  name: aString
		  sourceCode: aString
]

{ #category : 'tests' }
RiceEntityInImageTest >> testClass [

	self assert: (RiceClassDefinition named: 'RiceNode' copy) entityInImage identicalTo: RiceNode.
	self deny: (RiceClassDefinition named: 'RiClassThatDoesNotExist') canBeBrowsed
]

{ #category : 'tests' }
RiceEntityInImageTest >> testExtension [

	self assert: (RiceExtensionDefinition named: 'Object' packageName: 'Rita-Model') entityInImage identicalTo: Object
]

{ #category : 'tests' }
RiceEntityInImageTest >> testFileIsNotInTheImage [

	self deny: (RiceFileDefinition named: 'README.md' path: (RelativePath withAll: #( 'README.md' ))) canBeBrowsed.
	self deny: RiceRootDefinition new canBeBrowsed
]

{ #category : 'tests' }
RiceEntityInImageTest >> testGlobalThatIsNotAClass [

	self deny: (RiceClassDefinition named: 'Transcript') canBeBrowsed
]

{ #category : 'tests' }
RiceEntityInImageTest >> testMethod [

	self assert: (self methodNamed: 'children' inClassNamed: 'RiceNode' isMeta: false) entityInImage identicalTo: RiceNode >> #children.
	self deny: (self methodNamed: 'methodThatDoesNotExist' inClassNamed: 'RiceNode' isMeta: false) canBeBrowsed.
	self deny: (self methodNamed: 'children' inClassNamed: 'RiClassThatDoesNotExist' isMeta: false) canBeBrowsed
]

{ #category : 'tests' }
RiceEntityInImageTest >> testMethodOfTheClassSide [

	self assert: (self methodNamed: 'name:' inClassNamed: 'RiTagMark' isMeta: true) entityInImage identicalTo: RiTagMark class >> #name:.
	self deny: (self methodNamed: 'children' inClassNamed: 'RiceNode' isMeta: true) canBeBrowsed
]

{ #category : 'tests' }
RiceEntityInImageTest >> testPackage [

	self assert: (RicePackageDefinition named: 'Rita-Model') entityInImage identicalTo: RiceNode package.
	self deny: (RicePackageDefinition named: 'Rita-PackageThatDoesNotExist') canBeBrowsed
]

{ #category : 'tests' }
RiceEntityInImageTest >> testPropertyIsBrowsedInItsClass [

	| property |
	property := (RicePropertyDefinition named: 'comment')
		            containerIceDefinition: (RiceClassDefinition named: 'RiceNode');
		            yourself.
	self assert: property entityInImage identicalTo: RiceNode
]
