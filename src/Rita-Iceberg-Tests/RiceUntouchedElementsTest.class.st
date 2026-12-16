"
I check which untouched elements the diff of a git commit shows, for each choice of `RiUnchangedEntitiesScope` and each kind of element, through `RiElement>>#diffTo:showing:`.

My history has two commits on top of the skeleton of `RiceDiffQueryFixture`. The first adds, in RiMockPackage1, the class Root with the methods `a` and `c`, its subclass Child, and Other; and in RiMockPackage2, GrandChild, a subclass of Child, and Unrelated. The second changes `Root>>#a`, so that Root is the only touched class.

Instance variables:
- fixture: the `RiceDiffQueryFixture` that writes and commits the files, without its own scripted history.
- commit: the second commit, the one that changes `Root>>#a`.
"
Class {
	#name : 'RiceUntouchedElementsTest',
	#superclass : 'RiceTestCase',
	#instVars : [
		'fixture',
		'commit'
	],
	#category : 'Rita-Iceberg-Tests-Diff',
	#package : 'Rita-Iceberg-Tests',
	#tag : 'Diff'
}

{ #category : 'private' }
RiceUntouchedElementsTest >> classNamesOf: aDiff [

	^ (self nodesOf: aDiff such: [ :definition | definition isClassDefinition ]) collect: [ :node | node value definition name asString ] as: Set
]

{ #category : 'private' }
RiceUntouchedElementsTest >> diffShowing: aScopeClass kinds: kinds [

	| riCommit |
	riCommit := fixture riRepository commitAtSha: commit id.
	^ riCommit diffTo: riCommit ancestors first showing: (aScopeClass new
		   kinds: kinds;
		   yourself)
]

{ #category : 'private' }
RiceUntouchedElementsTest >> nodesOf: aDiff such: aBlock [

	| nodes |
	nodes := OrderedCollection new.
	aDiff tree allChildrenDo: [ :node | (aBlock value: node value definition) ifTrue: [ nodes add: node ] ].
	^ nodes
]

{ #category : 'private' }
RiceUntouchedElementsTest >> packageNamesOf: aDiff [

	^ (self nodesOf: aDiff such: [ :definition | definition isPackageDefinition ]) collect: [ :node | node value definition name asString ] as: Set
]

{ #category : 'running' }
RiceUntouchedElementsTest >> setUp [

	super setUp.
	fixture := RiceDiffQueryFixture new
		           repository: self repository;
		           yourself.
	fixture writeSkeleton.
	self
		writeClassNamed: 'Root'
		superclass: 'Object'
		inPackage: fixture packageName1
		methods: {
			('a' -> '^ 1').
			('c' -> '^ 3') }.
	self
		writeClassNamed: 'Child'
		superclass: 'Root'
		inPackage: fixture packageName1
		methods: #(  ).
	self
		writeClassNamed: 'Other'
		superclass: 'Object'
		inPackage: fixture packageName1
		methods: #(  ).
	self
		writeClassNamed: 'GrandChild'
		superclass: 'Child'
		inPackage: fixture packageName2
		methods: #(  ).
	self
		writeClassNamed: 'Unrelated'
		superclass: 'Object'
		inPackage: fixture packageName2
		methods: #(  ).
	fixture commitWithMessage: 'Add the classes'.

	self
		writeClassNamed: 'Root'
		superclass: 'Object'
		inPackage: fixture packageName1
		methods: {
			('a' -> '^ 2').
			('c' -> '^ 3') }.
	commit := fixture commitWithMessage: 'Change Root>>a'
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testHierarchyShowsSuperclassesAndSubclassesOfTheTouchedClass [

	| diff |
	diff := self diffShowing: RiHierarchyScope kinds: #( #packages #classes ).
	self assert: (self classNamesOf: diff) equals: #( 'Root' 'Child' 'GrandChild' ) asSet
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testHierarchyWithoutPackagesDropsTheClassesOfUntouchedPackages [

	| diff |
	diff := self diffShowing: RiHierarchyScope kinds: #( #classes ).
	self assert: (self classNamesOf: diff) equals: #( 'Root' 'Child' ) asSet
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testMethodsKindShowsTheUntouchedMethodsOfTheTouchedClass [

	| diff methodNames |
	diff := self diffShowing: RiNoUnchangedEntitiesScope kinds: #( #methods ).
	methodNames := (self nodesOf: diff such: [ :definition | definition isMethodDefinition ]) collect: [ :node | node value definition name ].
	self assertCollection: methodNames hasSameElements: #( #a #c ).
	self assertEmpty: (self nodesOf: diff such: [ :definition | definition isPropertyDefinition ])
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testNoneShowsOnlyTheTouchedClass [

	| diff |
	diff := self diffShowing: RiNoUnchangedEntitiesScope kinds: #( #packages #classes ).
	self assert: (self classNamesOf: diff) equals: #( 'Root' ) asSet
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testPropertiesKindShowsTheUntouchedPropertiesOfTheTouchedClass [

	| diff |
	diff := self diffShowing: RiNoUnchangedEntitiesScope kinds: #( #properties ).
	self denyEmpty: (self nodesOf: diff such: [ :definition | definition isPropertyDefinition ]).
	self assertCollection: ((self nodesOf: diff such: [ :definition | definition isMethodDefinition ]) collect: [ :node | node value definition name ]) hasSameElements: #( #a )
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testRepositoryShowsAllClasses [

	| diff |
	diff := self diffShowing: RiRepositoryScope kinds: #( #packages #classes ).
	self assert: (self classNamesOf: diff) equals: #( 'Root' 'Child' 'Other' 'GrandChild' 'Unrelated' ) asSet.
	self assert: (self packageNamesOf: diff) equals: {
		fixture packageName1.
		fixture packageName2 } asSet
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testRepositoryWithoutClassesShowsEmptyUntouchedPackages [

	| diff |
	diff := self diffShowing: RiRepositoryScope kinds: #( #packages ).
	self assert: (self classNamesOf: diff) equals: #( 'Root' ) asSet.
	self assert: (self packageNamesOf: diff) equals: {
		fixture packageName1.
		fixture packageName2 } asSet
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testTouchedPackagesShowTheirOtherClasses [

	| diff |
	diff := self diffShowing: RiChangedPackagesScope kinds: #( #packages #classes ).
	self assert: (self classNamesOf: diff) equals: #( 'Root' 'Child' 'Other' ) asSet.
	self assert: (self packageNamesOf: diff) equals: { fixture packageName1 } asSet
]

{ #category : 'tests' }
RiceUntouchedElementsTest >> testUntouchedClassHasNoChildren [

	| diff |
	diff := self diffShowing: RiChangedPackagesScope kinds: #( #packages #classes #methods #properties ).
	self assertEmpty: (self nodesOf: diff such: [ :definition | definition isClassDefinition and: [ definition name = #Other ] ]) first children
]

{ #category : 'private' }
RiceUntouchedElementsTest >> writeClassNamed: className superclass: superclassName inPackage: packageName methods: selectorsAndBodies [

	fixture writeFileAt: packageName , '/' , className , '.class.st' with: ((fixture
		  tonelClassNamed: className
		  inPackage: packageName
		  instanceVariables: #(  )
		  methods: selectorsAndBodies) copyReplaceAll: '#superclass : ''Object''' with: '#superclass : ''' , superclassName , '''')
]
