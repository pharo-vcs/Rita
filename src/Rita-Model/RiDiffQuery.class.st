"
I find the nodes of the tree of a `RiceDiff` by the kind of entity they hold: packages, classes and traits, method extensions or files. The canvas asks me what to draw, and `RiFullDiffPresenter` asks me the leaves to go through with the next and back shortcuts.

I answer the nodes of the tree themselves, not copies, because the tree and the canvas share them.

## Implementation Notes

I keep the tree I query after the first query: create a new query for another diff or another value of `#onlyConsiderChanged:`.

Nothing in the UI sets `#onlyConsiderChanged:` to false. The untouched elements shown next to the changes come from the diff itself, see `RiUnchangedEntitiesScope`.

## Variables

### Instance variables

- **diff** (`RiceDiff`): the diff to query.
- **onlyConsiderChanged** (`Boolean`): whether to query the tree of the diff, which is the default, or a tree built from all the files of both versions.
- **treeToQuery** (`RiceNode`): the root of the queried tree, nil until the first query.
"
Class {
	#name : 'RiDiffQuery',
	#superclass : 'Object',
	#instVars : [
		'diff',
		'onlyConsiderChanged',
		'treeToQuery'
	],
	#category : 'Rita-Model-Diff',
	#package : 'Rita-Model',
	#tag : 'Diff'
}

{ #category : 'accessing' }
RiDiffQuery >> allLeafChildren [
	^ Array streamContents: [ :stream |
		self treeToQuery allLeavesDo: [ :iceNode |
			stream nextPut: iceNode ] ]
]

{ #category : 'private' }
RiDiffQuery >> basicTreeToQuery [
	^ self onlyConsiderChanged
		ifTrue: [ diff tree ]
		ifFalse: [
			"FIX"
			RiceDiff new
				sourceVersion: diff sourceVersion;
				targetVersion: diff targetVersion;
				buildForAllFiles;
				mergedTree ]
]

{ #category : 'accessing' }
RiDiffQuery >> diff [
	^ diff
]

{ #category : 'accessing' }
RiDiffQuery >> diff: anIceDiff [
	diff := anIceDiff
]

{ #category : 'initialization' }
RiDiffQuery >> initialize [
	super initialize.
	
	onlyConsiderChanged := true.
]

{ #category : 'accessing' }
RiDiffQuery >> nodesForBehaviors [
	^ self nodesThatSatisfy: [ :iceNode |
		iceNode value definition isClassDefinition or: [
		iceNode value definition isTraitDefinition ] ]

]

{ #category : 'accessing' }
RiDiffQuery >> nodesForFiles [
	^ self nodesThatSatisfy: [ :iceNode |
		iceNode value definition isFileDefinition ]

]

{ #category : 'accessing' }
RiDiffQuery >> nodesForMethodExtensions [
	^ self nodesThatSatisfy: [ :iceNode |
		iceNode value definition isExtensionDefinition ]
]

{ #category : 'accessing' }
RiDiffQuery >> nodesForPackages [
	^ self nodesThatSatisfy: [ :iceNode |
		iceNode value definition isPackageDefinition ]
]

{ #category : 'accessing' }
RiDiffQuery >> nodesThatSatisfy: aBlock [
	^ Array streamContents: [ :stream |
		self treeToQuery allChildrenDo: [ :iceNode |
			(aBlock value: iceNode) ifTrue: [
				stream nextPut: iceNode ] ] ]
]

{ #category : 'accessing' }
RiDiffQuery >> onlyConsiderChanged [
	^ onlyConsiderChanged
]

{ #category : 'accessing' }
RiDiffQuery >> onlyConsiderChanged: anObject [
	onlyConsiderChanged := anObject
]

{ #category : 'accessing' }
RiDiffQuery >> treeToQuery [
	^ treeToQuery ifNil: [ treeToQuery := self basicTreeToQuery ]
]
