"
I find the nodes of the tree of a `RiceDiff` by the kind of entity they hold: packages, classes and traits, method extensions or files. The canvas asks me what to draw, and `RiFullDiffPresenter` asks me the leaves to go through with the next and back shortcuts.

I answer the nodes of the tree themselves, not copies, because the tree and the canvas share them. The entities without changes shown next to the changes come from the diff itself, see `RiUnchangedEntitiesScope`.

## Variables

### Instance variables

- **diff** (`RiceDiff`): the diff to query.
"
Class {
	#name : 'RiDiffQuery',
	#superclass : 'Object',
	#instVars : [
		'diff'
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

{ #category : 'accessing' }
RiDiffQuery >> diff [
	^ diff
]

{ #category : 'accessing' }
RiDiffQuery >> diff: anIceDiff [
	diff := anIceDiff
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
RiDiffQuery >> treeToQuery [

	^ diff tree
]
