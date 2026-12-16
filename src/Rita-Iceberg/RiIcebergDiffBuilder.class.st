"
I build the `RiceDiff` between two versions of Iceberg, which are commits or the working copy. I ask Iceberg what changed between them, and read only that in both versions, with a `RiceChangeImporter`. This gives the two trees of definitions that `RiceDiff` compares. `RiceDiff` itself knows nothing of Iceberg.

```
(RiIcebergDiffBuilder newVersion: aCommit oldVersion: anotherCommit) build
```

With `#buildShowing:`, I also read the packages where a `RiUnchangedEntitiesScope` looks for entities without changes.

## Variables

### Instance variables

- **newVersion** (`Object`): the Iceberg version whose additions are shown as added.
- **oldVersion** (`Object`): the Iceberg version it is compared to.
- **writerClass** (`Class`): the Iceberg writer of the repository, which knows the directories that are packages. I keep it because asking it takes long.
"
Class {
	#name : 'RiIcebergDiffBuilder',
	#superclass : 'Object',
	#instVars : [
		'newVersion',
		'oldVersion',
		'writerClass'
	],
	#category : 'Rita-Iceberg-Changes',
	#package : 'Rita-Iceberg',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiIcebergDiffBuilder class >> newVersion: anIceVersion oldVersion: anotherIceVersion [

	^ self new
		  newVersion: anIceVersion;
		  oldVersion: anotherIceVersion;
		  yourself
]

{ #category : 'building' }
RiIcebergDiffBuilder >> build [
	"Answer the diff with only the changes."

	| changes |
	changes := self changes.
	^ RiceDiff newTree: (self treeOf: newVersion for: changes) oldTree: (self treeOf: oldVersion for: changes)
]

{ #category : 'building' }
RiIcebergDiffBuilder >> buildShowing: aRiUnchangedEntitiesScope [
	"Answer the diff with the changes and the entities without changes aRiUnchangedEntitiesScope chooses."

	| changes |
	changes := (RiUntouchedPackagesReader builder: self) changesShowing: aRiUnchangedEntitiesScope from: self changes asArray.
	^ RiceDiff newTree: (self treeOf: newVersion for: changes) oldTree: (self treeOf: oldVersion for: changes) showing: aRiUnchangedEntitiesScope
]

{ #category : 'private' }
RiIcebergDiffBuilder >> changes [

	^ newVersion changesTo: oldVersion
]

{ #category : 'testing' }
RiIcebergDiffBuilder >> isCodeSubdirectory: aNode [
	"Answer whether aNode is the directory of the repository that contains the packages."

	^ (self repository location resolve: aNode path) pathString = self repository subdirectoryReference pathString
]

{ #category : 'testing' }
RiIcebergDiffBuilder >> isValidPackage: aFileReference [

	^ self writerClass isValidPackage: aFileReference
]

{ #category : 'accessing' }
RiIcebergDiffBuilder >> newVersion: anIceVersion [

	newVersion := anIceVersion
]

{ #category : 'accessing' }
RiIcebergDiffBuilder >> oldVersion: anIceVersion [

	oldVersion := anIceVersion
]

{ #category : 'accessing' }
RiIcebergDiffBuilder >> repository [

	^ newVersion repository
]

{ #category : 'private' }
RiIcebergDiffBuilder >> treeOf: anIceVersion for: changes [
	"Answer the tree of the definitions of anIceVersion that changes touch. Iceberg gives its changes in any order, but the methods of a class that has several changed files must always come in the same one, so I sort the changes by their description, which has their path or their package."

	| root importer |
	root := RiceNode value: RiceRootDefinition new.
	importer := RiceChangeImporter new
		            builder: self;
		            version: anIceVersion;
		            parentNode: root;
		            yourself.
	(changes asArray sorted: [ :change | change displayingProgressString ] ascending) do: [ :change | change accept: importer ].
	^ root
]

{ #category : 'accessing' }
RiIcebergDiffBuilder >> versions [

	^ {
		  newVersion.
		  oldVersion }
]

{ #category : 'accessing' }
RiIcebergDiffBuilder >> writerClass [
	"I keep it because obtaining the writer class is an expensive operation (600ms per call)"

	^ writerClass ifNil: [ writerClass := self repository writerClass ]
]
