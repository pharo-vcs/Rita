"
I check that the tree of a `RiceDiff` does not depend on the order of the changes: the directories, the packages and the classes are sorted by name, and the methods of a class keep the order of its source.
"
Class {
	#name : 'RiceDiffOrderTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
RiceDiffOrderTest >> testContainersAreSortedByNameAndMethodsKeepTheirOrder [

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
