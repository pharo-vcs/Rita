"
I check `RiDiff` without backend, on trees of definitions built by hand: what it shows, and that its order does not depend on the order of these trees. The directories, the packages and the classes are sorted by name, and the methods of a class keep the order of its source.
"
Class {
	#name : 'RiDiffTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
RiDiffTest >> operationsOfMethodsIn: aDiff [
	"Answer the selector and the class of the operation of each method of aDiff."

	^ aDiff tree allChildren asArray select: [ :node | node value definition isMethodDefinition ] thenCollect: [ :node | node value definition name -> node value class ]
]

{ #category : 'tests' }
RiDiffTest >> testContainersAreSortedByNameAndMethodsKeepTheirOrder [

	| tree packageNode classNode |
	tree := RiNode value: (RiNoModification definition: RiRootDefinition new).
	tree addChild: (RiNoModification definition: (RiPackageDefinition named: 'Zoo')).
	packageNode := tree addChild: (RiNoModification definition: (RiPackageDefinition named: 'Alpha')).
	classNode := packageNode addChild: (RiNoModification definition: (RiClassDefinition named: 'Second')).
	packageNode addChild: (RiNoModification definition: (RiClassDefinition named: 'First')).
	#( zebra ant ) do: [ :selector |
		classNode addChild: (RiNoModification definition: (RiMethodDefinition
			  className: 'Second'
			  classIsMeta: false
			  protocol: 'accessing'
			  name: selector
			  sourceCode: selector)) ].

	RiDiff new sortContainersIn: tree.

	self assert: (tree children collect: [ :node | node value name ]) asArray equals: #( 'Alpha' 'Zoo' ).
	self assert: (packageNode children collect: [ :node | node value name ]) asArray equals: #( 'First' 'Second' ).
	self assert: (classNode children collect: [ :node | node value name ]) asArray equals: #( zebra ant )
]

{ #category : 'tests' }
RiDiffTest >> testSameTreesShowNothing [

	self assert: (RiDiff newTree: (self treeWithMethods: { (#same -> 'same ^ 1') }) oldTree: (self treeWithMethods: { (#same -> 'same ^ 1') })) isEmpty
]

{ #category : 'tests' }
RiDiffTest >> testShowsOnlyTheChanges [

	| diff |
	diff := RiDiff
		        newTree: (self treeWithMethods: {
			         (#same -> 'same ^ 1').
			         (#changed -> 'changed ^ 2').
			         (#added -> 'added ^ self foo') })
		        oldTree: (self treeWithMethods: {
			         (#same -> 'same ^ 1').
			         (#changed -> 'changed ^ 1').
			         (#removed -> 'removed ^ self bar') }).

	self assertCollection: (self operationsOfMethodsIn: diff) hasSameElements: {
		(#changed -> RiModification).
		(#added -> RiAddition).
		(#removed -> RiRemoval) }
]

{ #category : 'tests' }
RiDiffTest >> testShowsTheUnchangedEntitiesOfTheScope [

	| diff |
	diff := RiDiff
		        newTree: (self treeWithMethods: {
			         (#same -> 'same ^ 1').
			         (#added -> 'added ^ 2') })
		        oldTree: (self treeWithMethods: { (#same -> 'same ^ 1') })
		        showing: (RiRepositoryScope new
			         kinds: #( methods );
			         yourself).

	self assertCollection: (self operationsOfMethodsIn: diff) hasSameElements: {
		(#same -> RiNoModification).
		(#added -> RiAddition) }
]

{ #category : 'helpers' }
RiDiffTest >> treeWithMethods: selectorsAndSources [
	"Answer the tree of a package Foo with a class Bar that has these methods."

	| tree classNode |
	tree := RiNode value: RiRootDefinition new.
	classNode := (tree addChild: (RiPackageDefinition named: 'Foo')) addChild: (RiClassDefinition named: 'Bar').
	selectorsAndSources do: [ :pair |
		classNode addChild: (RiMethodDefinition
			 className: 'Bar'
			 classIsMeta: false
			 protocol: 'accessing'
			 name: pair key
			 sourceCode: pair value) ].
	^ tree
]
