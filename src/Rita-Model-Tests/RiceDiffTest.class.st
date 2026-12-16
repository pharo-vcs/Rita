"
I check `RiceDiff` without backend, on trees of definitions built by hand: what it shows, and that its order does not depend on the order of these trees. The directories, the packages and the classes are sorted by name, and the methods of a class keep the order of its source.
"
Class {
	#name : 'RiceDiffTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
RiceDiffTest >> operationsOfMethodsIn: aDiff [
	"Answer the selector and the class of the operation of each method of aDiff."

	^ aDiff tree allChildren asArray select: [ :node | node value definition isMethodDefinition ] thenCollect: [ :node | node value definition name -> node value class ]
]

{ #category : 'tests' }
RiceDiffTest >> testContainersAreSortedByNameAndMethodsKeepTheirOrder [

	| tree packageNode classNode |
	tree := RiceNode value: (RiceNoModification definition: RiceRootDefinition new).
	tree addChild: (RiceNoModification definition: (RicePackageDefinition named: 'Zoo')).
	packageNode := tree addChild: (RiceNoModification definition: (RicePackageDefinition named: 'Alpha')).
	classNode := packageNode addChild: (RiceNoModification definition: (RiceClassDefinition named: 'Second')).
	packageNode addChild: (RiceNoModification definition: (RiceClassDefinition named: 'First')).
	#( zebra ant ) do: [ :selector |
		classNode addChild: (RiceNoModification definition: (RiceMethodDefinition
			  className: 'Second'
			  classIsMeta: false
			  protocol: 'accessing'
			  name: selector
			  sourceCode: selector)) ].

	RiceDiff new sortContainersIn: tree.

	self assert: (tree children collect: [ :node | node value name ]) asArray equals: #( 'Alpha' 'Zoo' ).
	self assert: (packageNode children collect: [ :node | node value name ]) asArray equals: #( 'First' 'Second' ).
	self assert: (classNode children collect: [ :node | node value name ]) asArray equals: #( zebra ant )
]

{ #category : 'tests' }
RiceDiffTest >> testSameTreesShowNothing [

	self assert: (RiceDiff newTree: (self treeWithMethods: { (#same -> 'same ^ 1') }) oldTree: (self treeWithMethods: { (#same -> 'same ^ 1') })) isEmpty
]

{ #category : 'tests' }
RiceDiffTest >> testShowsOnlyTheChanges [

	| diff |
	diff := RiceDiff
		        newTree: (self treeWithMethods: {
			         (#same -> 'same ^ 1').
			         (#changed -> 'changed ^ 2').
			         (#added -> 'added ^ self foo') })
		        oldTree: (self treeWithMethods: {
			         (#same -> 'same ^ 1').
			         (#changed -> 'changed ^ 1').
			         (#removed -> 'removed ^ self bar') }).

	self assertCollection: (self operationsOfMethodsIn: diff) hasSameElements: {
		(#changed -> RiceModification).
		(#added -> RiceAddition).
		(#removed -> RiceRemoval) }
]

{ #category : 'tests' }
RiceDiffTest >> testShowsTheUnchangedEntitiesOfTheScope [

	| diff |
	diff := RiceDiff
		        newTree: (self treeWithMethods: {
			         (#same -> 'same ^ 1').
			         (#added -> 'added ^ 2') })
		        oldTree: (self treeWithMethods: { (#same -> 'same ^ 1') })
		        showing: (RiRepositoryScope new
			         kinds: #( methods );
			         yourself).

	self assertCollection: (self operationsOfMethodsIn: diff) hasSameElements: {
		(#same -> RiceNoModification).
		(#added -> RiceAddition) }
]

{ #category : 'helpers' }
RiceDiffTest >> treeWithMethods: selectorsAndSources [
	"Answer the tree of a package Foo with a class Bar that has these methods."

	| tree classNode |
	tree := RiceNode value: RiceRootDefinition new.
	classNode := (tree addChild: (RicePackageDefinition named: 'Foo')) addChild: (RiceClassDefinition named: 'Bar').
	selectorsAndSources do: [ :pair |
		classNode addChild: (RiceMethodDefinition
			 className: 'Bar'
			 classIsMeta: false
			 protocol: 'accessing'
			 name: pair key
			 sourceCode: pair value) ].
	^ tree
]
