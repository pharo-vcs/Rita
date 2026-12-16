"
I build the `RiDiff` between two versions of Iceberg, which are commits or the working copy. I ask Iceberg what changed between them, and read only that in both versions, with a `RiceChangeImporter`. This gives the two trees of definitions that `RiDiff` compares. `RiDiff` itself knows nothing of Iceberg.

```
(RiceDiffBuilder newVersion: aCommit oldVersion: anotherCommit) build
```

With `#buildShowing:`, I also read the packages where a `RiUnchangedEntitiesScope` looks for entities without changes.

## Variables

### Instance variables

- **newVersion** (`Object`): the Iceberg version whose additions are shown as added.
- **oldVersion** (`Object`): the Iceberg version it is compared to.
- **writerClass** (`Class`): the Iceberg writer of the repository, which knows the directories that are packages. I keep it because asking it takes long.
"
Class {
	#name : 'RiceDiffBuilder',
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
RiceDiffBuilder class >> newVersion: anIceVersion oldVersion: anotherIceVersion [

	^ self new
		  newVersion: anIceVersion;
		  oldVersion: anotherIceVersion;
		  yourself
]

{ #category : 'building' }
RiceDiffBuilder >> build [
	"Answer the diff with only the changes."

	| changes |
	changes := self changes.
	^ RiDiff newTree: (self treeOf: newVersion for: changes) oldTree: (self treeOf: oldVersion for: changes)
]

{ #category : 'building' }
RiceDiffBuilder >> buildShowing: aRiUnchangedEntitiesScope [
	"Answer the diff with the changes and the entities without changes aRiUnchangedEntitiesScope chooses."

	| changes |
	changes := (RiceUntouchedPackagesReader builder: self) changesShowing: aRiUnchangedEntitiesScope from: self changes asArray.
	^ RiDiff newTree: (self treeOf: newVersion for: changes) oldTree: (self treeOf: oldVersion for: changes) showing: aRiUnchangedEntitiesScope
]

{ #category : 'private' }
RiceDiffBuilder >> changes [

	^ newVersion changesTo: oldVersion
]

{ #category : 'testing' }
RiceDiffBuilder >> isCodeSubdirectory: aNode [
	"Answer whether aNode is the directory of the repository that contains the packages."

	^ (self repository location resolve: aNode path) pathString = self repository subdirectoryReference pathString
]

{ #category : 'testing' }
RiceDiffBuilder >> isValidPackage: aFileReference [

	^ self writerClass isValidPackage: aFileReference
]

{ #category : 'accessing' }
RiceDiffBuilder >> newVersion: anIceVersion [

	newVersion := anIceVersion
]

{ #category : 'accessing' }
RiceDiffBuilder >> oldVersion: anIceVersion [

	oldVersion := anIceVersion
]

{ #category : 'accessing' }
RiceDiffBuilder >> repository [

	^ newVersion repository
]

{ #category : 'private' }
RiceDiffBuilder >> treeOf: anIceVersion for: changes [
	"Answer the tree of the definitions of anIceVersion that changes touch. Iceberg gives its changes in any order, but the methods of a class that has several changed files must always come in the same one, so I sort the changes by their description, which has their path or their package."

	| root importer |
	root := RiNode value: RiRootDefinition new.
	importer := RiceChangeImporter new
		            builder: self;
		            version: anIceVersion;
		            parentNode: root;
		            yourself.
	(changes asArray sorted: [ :change | change displayingProgressString ] ascending) do: [ :change | change accept: importer ].
	^ root
]

{ #category : 'accessing' }
RiceDiffBuilder >> versions [

	^ {
		  newVersion.
		  oldVersion }
]

{ #category : 'accessing' }
RiceDiffBuilder >> writerClass [
	"I keep it because obtaining the writer class is an expensive operation (600ms per call)"

	^ writerClass ifNil: [ writerClass := self repository writerClass ]
]
