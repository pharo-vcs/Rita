"
I find, in the merged tree of a `RiceDiff`, the entities that moved or were renamed, and pair the removal at their former place with the addition at their new place. The addition becomes a `RiceMove` or a `RiceRename`, the removal a `RiceMoveOrigin`, and they know each other. An entity renamed in the same parent, such as a method renamed in its class, would have both places side by side: I remove the removal from the tree instead, and its `RiceRename` has no origin.

`RiceDiff>>#buildForChanges:` runs me on its merged tree, before it keeps only the nodes with changes:
```
(RiceMoveDetector diff: aRiceDiff) detectIn: aMergedTree
```

I pair, in this order:
1. classes, traits and extensions: the same name in another package is a move; another name with enough methods and variables in common is a rename. Enough is the setting ""Similarity of a renamed class"" of the group ""Git change visualiser - Rita"" in the Tools settings, 70% by default, kept in `RiceMoveDetector class>>#minimumSimilarityPercentage`;
2. methods: the same source in another class is a move; the same body under another selector is a rename, even in another class;
3. variables: the same name and kind in another class is a move, such as a pulled up instance variable;
4. files that are not code: the same name in another directory is a move; the same contents under another name is a rename.

Pairing classes first matters: when a class moves or is renamed, I merge its old contents with its new ones (with `RiceDiff>>#mergedTreeOf:with:`), so its methods are compared with themselves and no longer look removed and added.

Except for the renamed classes, I pair two nodes only when each one is the only match of the other. When two removed methods have the same body, for example, I pair neither: a wrong pair would mislead more than a removal and an addition.

Instance variables:
- diff: the `RiceDiff` whose tree I look at, which also merges the contents of paired classes.
- tree: the merged tree I change in place.
- minimumSimilarity: the share, between 0 and 1, of methods and variables two classes must have in common to be one class renamed. It comes from the setting unless it is given to me, as the tests do.

Class-side instance variables:
- minimumSimilarityPercentage: the value of the setting, or nil for its default.
"
Class {
	#name : 'RiceMoveDetector',
	#superclass : 'Object',
	#instVars : [
		'diff',
		'tree',
		'minimumSimilarity'
	],
	#classInstVars : [
		'minimumSimilarityPercentage'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'settings' }
RiceMoveDetector class >> defaultMinimumSimilarityPercentage [

	^ 70
]

{ #category : 'instance creation' }
RiceMoveDetector class >> diff: aRiceDiff [

	^ self new
		  diff: aRiceDiff;
		  yourself
]

{ #category : 'settings' }
RiceMoveDetector class >> minimumSimilarityPercentage [
	"Answer the percentage of methods and variables two classes must have in common to be one class renamed."

	^ minimumSimilarityPercentage ifNil: [ self defaultMinimumSimilarityPercentage ]
]

{ #category : 'settings' }
RiceMoveDetector class >> minimumSimilarityPercentage: anInteger [

	minimumSimilarityPercentage := anInteger
]

{ #category : 'settings' }
RiceMoveDetector class >> settingsOn: aBuilder [

	<systemsettings>
	(aBuilder group: #rita)
		label: 'Git change visualiser - Rita';
		parentName: #tools;
		description: 'Settings of Rita, which shows the changes of git commits as pictures';
		with: [
			(aBuilder range: #minimumSimilarityPercentage)
				target: self;
				label: 'Similarity of a renamed class (%)';
				description:
					'A class removed and a class added are shown as one class renamed when at least this percentage of their methods and variables are the same. Methods, variables and files are renamed only when their contents are the same.';
				defaultValue: self defaultMinimumSimilarityPercentage;
				range: (0 to: 100 by: 5) ]
]

{ #category : 'private' }
RiceMoveDetector >> addedNodesSuchThat: aBlock [

	^ tree allChildren select: [ :node | node value isAddition and: [ aBlock value: node definition ] ]
]

{ #category : 'pairing' }
RiceMoveDetector >> bodyKeyOf: aMethodDefinition [
	"Answer what a renamed method keeps: the number of its arguments and its formatted body, or nil when its body is empty or does not parse."

	| methodNode |
	methodNode := [ aMethodDefinition ast ] on: Error do: [ ^ nil ].
	methodNode body statements ifEmpty: [ ^ nil ].
	^ methodNode arguments size -> methodNode body formattedCode
]

{ #category : 'pairing' }
RiceMoveDetector >> comparableContentsOf: aNode [

	^ (aNode children select: [ :child | child definition isMethodDefinition or: [ child definition isVariableDefinition ] ] thenCollect: [ :child | child key -> child definition contents ]) asSet
]

{ #category : 'linking' }
RiceMoveDetector >> containerNameOf: aNode [

	^ aNode parent definition name ifNil: [ '' ]
]

{ #category : 'detecting' }
RiceMoveDetector >> detectIn: aTree [
	"Pair the entities of aTree, a merged tree of operations, that moved or were renamed. Change aTree in place."

	tree := aTree.
	self pairMethodContainers.
	self pairMethods.
	self pairVariables.
	self pairFiles
]

{ #category : 'initialization' }
RiceMoveDetector >> diff: aRiceDiff [

	diff := aRiceDiff
]

{ #category : 'linking' }
RiceMoveDetector >> link: removedNode to: addedNode [
	"Make addedNode the new place of the entity removed at removedNode. When the entity was only renamed, in the same parent, its old name is dropped from the tree: the renamed entity is drawn in its place. Otherwise removedNode becomes its former place."

	| move origin |
	move := (removedNode definition name = addedNode definition name ifTrue: [ RiceMove ] ifFalse: [ RiceRename ]) newDefinition: addedNode definition oldDefinition: removedNode definition.
	move originContainerName: (self containerNameOf: removedNode).
	self mergeContentsOf: removedNode into: addedNode.
	addedNode value: move.
	(move isRename and: [ removedNode parent == addedNode parent ]) ifTrue: [ ^ removedNode parent removeChild: removedNode ].
	origin := RiceMoveOrigin definition: removedNode definition.
	move origin: origin.
	origin
		destination: move;
		destinationContainerName: (self containerNameOf: addedNode).
	removedNode value: origin
]

{ #category : 'linking' }
RiceMoveDetector >> mergeContentsOf: removedNode into: addedNode [
	"Replace the children of addedNode, all additions, by the comparison of its contents with the ones of removedNode, and leave removedNode empty."

	| merged |
	merged := diff mergedTreeOf: (addedNode collect: [ :operation | operation definition ]) with: (removedNode collect: [ :operation | operation definition ]).
	addedNode children do: [ :child | addedNode removeChild: child ].
	removedNode children do: [ :child | removedNode removeChild: child ].
	merged children do: [ :child | addedNode addNode: child ]
]

{ #category : 'accessing' }
RiceMoveDetector >> minimumSimilarity [
	"Answer the share of methods and variables two classes must have in common to be one class renamed. It comes from the setting of my class unless it was given to me."

	^ minimumSimilarity ifNil: [ minimumSimilarity := self class minimumSimilarityPercentage / 100 ]
]

{ #category : 'accessing' }
RiceMoveDetector >> minimumSimilarity: aFraction [

	minimumSimilarity := aFraction
]

{ #category : 'pairing' }
RiceMoveDetector >> mostSimilarTo: aNode in: candidateNodes [
	"Answer the node of candidateNodes, not paired yet and of the same kind as aNode, whose contents are the most similar to the contents of aNode, or nil when none reaches the minimum similarity."

	| best bestSimilarity |
	bestSimilarity := self minimumSimilarity.
	candidateNodes do: [ :candidate |
		(candidate value isAddition or: [ candidate value isRemoval ]) ifTrue: [
			candidate definition class = aNode definition class ifTrue: [
				| similarity |
				similarity := self similarityOf: aNode with: candidate.
				similarity >= bestSimilarity ifTrue: [
					best := candidate.
					bestSimilarity := similarity ] ] ] ].
	^ best
]

{ #category : 'pairing' }
RiceMoveDetector >> pairFiles [

	| isFile |
	isFile := [ :definition | definition isFileDefinition ].
	self pairUniqueIn: (self removedNodesSuchThat: isFile) with: (self addedNodesSuchThat: isFile) by: [ :definition | definition name ].
	self pairUniqueIn: (self removedNodesSuchThat: isFile) with: (self addedNodesSuchThat: isFile) by: [ :definition | definition contents ifEmpty: [ nil ] ]
]

{ #category : 'pairing' }
RiceMoveDetector >> pairMethodContainers [

	| isMethodContainer isClassOrTrait |
	isMethodContainer := [ :definition | definition isClassDefinition or: [ definition isTraitDefinition or: [ definition isExtensionDefinition ] ] ].
	self pairUniqueIn: (self removedNodesSuchThat: isMethodContainer) with: (self addedNodesSuchThat: isMethodContainer) by: [ :definition | definition class -> definition name ].

	isClassOrTrait := [ :definition | definition isClassDefinition or: [ definition isTraitDefinition ] ].
	self pairSimilarIn: (self removedNodesSuchThat: isClassOrTrait) with: (self addedNodesSuchThat: isClassOrTrait)
]

{ #category : 'pairing' }
RiceMoveDetector >> pairMethods [

	| isMethod |
	isMethod := [ :definition | definition isMethodDefinition ].
	self pairUniqueIn: (self removedNodesSuchThat: isMethod) with: (self addedNodesSuchThat: isMethod) by: [ :definition | definition sourceCode ].
	self pairUniqueIn: (self removedNodesSuchThat: isMethod) with: (self addedNodesSuchThat: isMethod) by: [ :definition | self bodyKeyOf: definition ]
]

{ #category : 'pairing' }
RiceMoveDetector >> pairSimilarIn: removedNodes with: addedNodes [
	"Pair each removed node with the added node of the same kind whose contents are the most similar to its own, when the removed node is also the most similar to the added one."

	removedNodes do: [ :removedNode |
		(self mostSimilarTo: removedNode in: addedNodes) ifNotNil: [ :addedNode | (self mostSimilarTo: addedNode in: removedNodes) == removedNode ifTrue: [ self link: removedNode to: addedNode ] ] ]
]

{ #category : 'pairing' }
RiceMoveDetector >> pairUniqueIn: removedNodes with: addedNodes by: aBlock [
	"Pair each removed node with the added node that has the same key, the value of aBlock for their definitions, when no other node has this key. A nil key pairs nothing."

	| addedByKey |
	addedByKey := addedNodes groupedBy: [ :node | aBlock value: node definition ].
	(removedNodes groupedBy: [ :node | aBlock value: node definition ]) keysAndValuesDo: [ :key :removed |
		key ifNotNil: [ addedByKey at: key ifPresent: [ :added | (removed size = 1 and: [ added size = 1 ]) ifTrue: [ self link: removed first to: added first ] ] ] ]
]

{ #category : 'pairing' }
RiceMoveDetector >> pairVariables [

	| isVariable |
	isVariable := [ :definition | definition isVariableDefinition ].
	self pairUniqueIn: (self removedNodesSuchThat: isVariable) with: (self addedNodesSuchThat: isVariable) by: [ :definition | definition name -> definition variableType ]
]

{ #category : 'private' }
RiceMoveDetector >> removedNodesSuchThat: aBlock [

	^ tree allChildren select: [ :node | node value isRemoval and: [ aBlock value: node definition ] ]
]

{ #category : 'pairing' }
RiceMoveDetector >> similarityOf: aNode with: anotherNode [
	"Answer the share of the methods and variables of the two nodes, with their contents, that both have: 1 when they have the same, 0 when they have nothing in common or nothing at all."

	| contents otherContents union |
	contents := self comparableContentsOf: aNode.
	otherContents := self comparableContentsOf: anotherNode.
	union := contents union: otherContents.
	union ifEmpty: [ ^ 0 ].
	^ (contents intersection: otherContents) size / union size
]
