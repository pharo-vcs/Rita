"
I am the difference between two versions of some code. I compare two trees of definitions, a tree of `RiceNode` whose values are `RiceDefinition`, and give one tree of operations: additions, removals, modifications, moves and renames.

A backend builds the two trees, and I know nothing of what it reads them from. `RiIcebergDiffBuilder` does it for Iceberg:

```
RiceDiff newTree: aNewTree oldTree: anOldTree.
RiceDiff newTree: aNewTree oldTree: anOldTree showing: aRiUnchangedEntitiesScope
```

The backend does not have to read everything: what both trees lack is just not shown. Both trees have a `RiceRootDefinition` at their root, and a definition in only one of them is an addition or a removal.

I merge the trees, sort their directories and packages, and let `RiceMoveDetector` pair what moved. Then I keep only the changes, or also the entities without changes that the scope chooses.

## Variables

### Instance variables

- **tree** (`RiceNode`): the operations to show, shared by the canvas and the tree of the UI.
- **mergedTree** (`RiceNode`): the operations on all the definitions of both trees, also those without changes.
"
Class {
	#name : 'RiceDiff',
	#superclass : 'Object',
	#instVars : [
		'tree',
		'mergedTree'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiceDiff class >> newTree: aNewTree oldTree: anOldTree [
	"Answer the diff that shows only the changes from anOldTree to aNewTree."

	^ self new
		  compareNewTree: aNewTree withOldTree: anOldTree;
		  yourself
]

{ #category : 'instance creation' }
RiceDiff class >> newTree: aNewTree oldTree: anOldTree showing: aRiUnchangedEntitiesScope [
	"Answer the diff that shows the changes from anOldTree to aNewTree, with the entities without changes aRiUnchangedEntitiesScope chooses."

	^ (self newTree: aNewTree oldTree: anOldTree)
		  showUnchangedEntitiesOf: aRiUnchangedEntitiesScope;
		  yourself
]

{ #category : 'patching' }
RiceDiff >> compareNewTree: aNewTree withOldTree: anOldTree [

	mergedTree := self mergedTreeOf: aNewTree with: anOldTree.
	self sortContainersIn: mergedTree.
	(RiceMoveDetector diff: self) detectIn: mergedTree.
	tree := mergedTree select: [ :operation | operation hasChanges ]
]

{ #category : 'accessing' }
RiceDiff >> diffTree: anIceTreeDiff [

	tree := anIceTreeDiff
]

{ #category : 'testing' }
RiceDiff >> isEmpty [
	
	^ tree isEmpty
]

{ #category : 'accessing' }
RiceDiff >> mergedTree [
	^ mergedTree
]

{ #category : 'operations' }
RiceDiff >> mergedTreeOf: leftTree with: rightTree [

	^ leftTree
		  mergeWith: rightTree
		  onLeft: [ :definition | RiceAddition definition: definition ]
		  onRight: [ :definition | RiceRemoval definition: definition ]
		  onMerge: [ :left :right | left = right ifTrue: [ RiceNoModification definition: left ] ifFalse: [ RiceModification newDefinition: left oldDefinition: right ] ]
]

{ #category : 'patching' }
RiceDiff >> showUnchangedEntitiesOf: aRiUnchangedEntitiesScope [

	tree := aRiUnchangedEntitiesScope selectFrom: mergedTree
]

{ #category : 'patching' }
RiceDiff >> sortContainersIn: aNode [
	"Sort by name the contents of the directories and the packages. A backend can give them in any order, and the same diff must always look the same. The contents of a class keep the order of its source."

	| definition |
	definition := aNode value definition.
	(definition isRootDefinition or: [ definition isDirectoryDefinition or: [ definition isPackageDefinition ] ]) ifFalse: [ ^ self ].
	aNode sortChildrenByKey.
	aNode childrenDo: [ :child | self sortContainersIn: child ]
]

{ #category : 'accessing' }
RiceDiff >> tree [
	^ tree
]
