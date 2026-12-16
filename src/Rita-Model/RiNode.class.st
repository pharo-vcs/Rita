"
I am a tree implementation used for diffing and merging.

I work by composition and not inheritance. My users should use the values of the node (kept in the #value instance variable) and not subclass myself.
Each node stores its child nodes in a dictionary, indexed by a key.

Tree API:
 - #/ access to children
 - #path get the path of the current node in the tree
 - #parent get the parent node of the current node
 - #rootNode get the root node of the current tree
 - #children get the children of the current node
 - #keys, #keysDo:, #includesKey: enumerate the keys of the node
 - #at:put, #childAt:ifAbsentPut:, #childAt:ifPresent:
 - #resolve:, #resolve:ifAbsent: resolve a path in the current node
 - #replaceBy: replaces the current node by another node
 - #replace:with: replaces the given child node by another node

Enumerating API:
 - #allSatisfy:
 - #anySatisfy:
 - #collect:
 - #detect:
 - #select:
 - #count:
 - #do:

Visiting API:
 - visit:

## Variables

### Instance variables

- **parent** (`RiNode`): the node that contains me, nil for the root.
- **childrenDictionary** (`SmallDictionary of String to RiNode`): my children by their key. Their order is the one shown to the user.
- **value** (`Object`): a `RiDefinition` in the tree of one version, or a `RiOperation` in the tree of a diff.
"
Class {
	#name : 'RiNode',
	#superclass : 'RiAbstractNode',
	#instVars : [
		'parent',
		'childrenDictionary',
		'value'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiNode class >> value: aValue [
	
	^ self new
		value: aValue;
		yourself
]

{ #category : 'instance creation' }
RiNode class >> value: aValue parent: aParentNode [ 
	
	^ (self value: aValue)
		parent: aParentNode;
		yourself
]

{ #category : 'accessing' }
RiNode >> / aString [ 
	
	^ childrenDictionary at: aString
]

{ #category : 'comparing' }
RiNode >> = anotherNode [

	^ (self basicEqualsTo: anotherNode)
		and: [ self children asSet = anotherNode children asSet ]
]

{ #category : 'visiting' }
RiNode >> accept: aVisitor [
	
	^ aVisitor visitTreeNode: self
]

{ #category : 'adding' }
RiNode >> addChild: aChild [
	
	^ self addNode: (self class value: aChild).
]

{ #category : 'adding' }
RiNode >> addNode: aNode [

	self at: aNode key put: aNode.
	^ aNode
]

{ #category : 'adding' }
RiNode >> addTo: anotherNode [
	
	anotherNode addNode: self
]

{ #category : 'accessing' }
RiNode >> allParentNodes [

	self hasParent ifFalse: [ ^ #() ].
	^ self parent withAllParentNodes

]

{ #category : 'accessing' }
RiNode >> allPathSegments [

	^ self withAllParentNodes collect: [ :each | each key ]
]

{ #category : 'enumerating' }
RiNode >> allSatisfy: aBlockClosure [ 
	
	(aBlockClosure value: self value)
		ifFalse: [ ^ false ].
		
	self childrenDo: [ :e |
		(e allSatisfy: aBlockClosure)
			ifFalse: [ ^ false ] ].

	^ true
]

{ #category : 'enumerating' }
RiNode >> anySatisfy: aBlockClosure [ 
	
	(aBlockClosure value: self value)
		ifTrue: [ ^ true ].
		
	self childrenDo: [ :e |
		(e anySatisfy: aBlockClosure)
			ifTrue: [ ^ true ] ].

	^ false
]

{ #category : 'accessing' }
RiNode >> at: aString put: aNode [ 
	
	aNode parent: self.
	childrenDictionary at: aString put: aNode
]

{ #category : 'comparing' }
RiNode >> basicEqualsTo: aNode [

	^ self value = aNode value
]

{ #category : 'accessing' }
RiNode >> childAt: aString ifAbsentPut: aBlock [

	^ childrenDictionary
		  at: aString
		  ifAbsent: [ self addChild: aBlock value ]
]

{ #category : 'accessing' }
RiNode >> childAt: aString ifPresent: aBlockClosure [

	^ childrenDictionary at: aString ifPresent: aBlockClosure
]

{ #category : 'accessing' }
RiNode >> children [
	"Answer the children in the order they were added."

	^ childrenDictionary values
]

{ #category : 'enumerating' }
RiNode >> collect: aBlock [
	| newNode |
	newNode := self class value: (aBlock value: self value).
	self childrenDo: [ :e |
		newNode addNode: (e collect: aBlock) ].
	^ newNode
]

{ #category : 'enumerating' }
RiNode >> collectWithPath: aBlock [
	| newNode |
	newNode := self class value: (aBlock value: self value value: self path).
	self childrenDo: [ :each |
		newNode addNode: (each collectWithPath: aBlock) ].
	^ newNode
]

{ #category : 'enumerating' }
RiNode >> count: aBlockClosure [ 
	
	| count |
	count := 0.
	(aBlockClosure value: self value)
		ifTrue: [ count := 1 ].
	
	self childrenDo: [ :each | count := count + (each count: aBlockClosure) ].
	^ count
]

{ #category : 'accessing' }
RiNode >> definition [
	
	^ value definition
]

{ #category : 'accessing' }
RiNode >> description [
	
	^ value description
]

{ #category : 'enumerating' }
RiNode >> detect: aBlock [
	^ (self firstNodeSuchThat: aBlock) value
]

{ #category : 'enumerating' }
RiNode >> do: aBlockClosure [ 
	
	aBlockClosure value: self value.
	self childrenDo: [ :node | node do: aBlockClosure ]
]

{ #category : 'enumerating' }
RiNode >> firstNodeSuchThat: conditionBlock ifNone: noneBlock [
	
	(conditionBlock value: self)
		ifTrue: [ ^ self ].
	
	self
		nextNodeSuchThat: conditionBlock
		ifFound: [ :found | ^ found ].
	
	^ self parent
		ifNil: noneBlock
		ifNotNil: [
			self parent
				nextChildNodeStartingFrom: self
				suchThat: conditionBlock
				ifNone: noneBlock ]
]

{ #category : 'testing' }
RiNode >> hasChanges [
	
	^ value hasChanges or: [ self children anySatisfy: [ :child | child hasChanges ] ]
]

{ #category : 'testing' }
RiNode >> hasParent [

	^ self parent isNotNil
]

{ #category : 'comparing' }
RiNode >> hash [

	^ self key hash
]

{ #category : 'accessing' }
RiNode >> includesKey: anObject [
	
	^ childrenDictionary includesKey: anObject
]

{ #category : 'initialization' }
RiNode >> initialize [

	super initialize.
	childrenDictionary := SmallDictionary new
]

{ #category : 'testing' }
RiNode >> isEmpty [
	
	^ childrenDictionary isEmpty
]

{ #category : 'testing' }
RiNode >> isEmptyNode [

	^ false
]

{ #category : 'accessing' }
RiNode >> key [
	
	^ value key
]

{ #category : 'accessing' }
RiNode >> keys [

	^ childrenDictionary keys
]

{ #category : 'accessing' }
RiNode >> keysDo: aBlockClosure [ 
	
	childrenDictionary keysDo: aBlockClosure
]

{ #category : 'enumerating' }
RiNode >> mergeWith: anotherTree onLeft: leftBlock onRight: rightBlock onMerge: mergeBlock [
	
	| mergedTree newNode |
	mergedTree := mergeBlock value: self value value: anotherTree value.
	newNode := self class value: mergedTree.
		
	self keysDo: [ :key |
		(anotherTree includesKey: key)
			ifTrue:  [ | childNode | 
				childNode := (self / key)
					mergeWith: anotherTree / key
					onLeft: leftBlock
					onRight: rightBlock
					onMerge: mergeBlock.
				childNode addTo: newNode ]
			ifFalse: [ 
				newNode addNode: ((self / key) collect: leftBlock) ] ].

	anotherTree keysDo: [ :key |
		(self includesKey: key)
			ifFalse: [ 
				newNode addNode: ((anotherTree / key) collect: rightBlock) ] ].

	^ newNode
]

{ #category : 'enumerating' }
RiNode >> mergeWith: anotherTree onMerge: mergeBlock [
	
	^ self
		mergeWith: anotherTree
		onLeft: [ :each | each ]
		onRight:  [ :each | each ]
		onMerge: mergeBlock
]

{ #category : 'enumerating' }
RiNode >> nextChildNodeStartingFrom: anIceNode suchThat: conditionBlock ifNone: noneBlock [ 
	
	| aCollection |
	aCollection := self children.
	(aCollection indexOf: anIceNode) + 1
		to: aCollection size do: [ :index | | item |
			item := aCollection at: index.
			(conditionBlock value: item)
				ifTrue: [ ^ item ].
			item
				nextNodeSuchThat: conditionBlock
				ifFound: [ :found | ^ found ] ].
	
	self parent ifNil: [^ noneBlock value ].
	
	^ self parent
		nextChildNodeStartingFrom: self
		suchThat: conditionBlock
		ifNone: noneBlock
]

{ #category : 'enumerating' }
RiNode >> nextNodeSuchThat: conditionBlock ifFound: foundBlock [ 
	
	self children do: [ :each |
		(conditionBlock value: each)
			ifTrue: [ ^ foundBlock value: each ].
		each
			nextNodeSuchThat: conditionBlock
			ifFound: [ :found | ^  foundBlock value: found  ] ].
]

{ #category : 'enumerating' }
RiNode >> nextNodeSuchThat: conditionBlock ifNone: noneBlock [
	
	self children do: [ :each |
		(conditionBlock value: each)
			ifTrue: [ ^ each ].
		each
			nextNodeSuchThat: conditionBlock
			ifFound: [ :found | ^ found  ] ].
	
	^ self parent
		nextChildNodeStartingFrom: self
		suchThat: conditionBlock
		ifNone: noneBlock
]

{ #category : 'accessing' }
RiNode >> parent [
	^ parent
]

{ #category : 'accessing' }
RiNode >> parent: anObject [
	
	parent := anObject
]

{ #category : 'accessing' }
RiNode >> path [
	
	^ RelativePath withAll: self allPathSegments
]

{ #category : 'printing' }
RiNode >> printOn: aStream [
	aStream
		nextPutAll: 'IceNode(';
		nextPutAll: self key asString;
		nextPutAll: ')'
]

{ #category : 'removing' }
RiNode >> removeChild: anIceNode [ 
	
	childrenDictionary removeKey: anIceNode key
]

{ #category : 'accessing' }
RiNode >> replace: oldNode with: newNode [
	
	self assert: oldNode name = newNode name.
	childrenDictionary at: oldNode name put: newNode
]

{ #category : 'accessing' }
RiNode >> replaceBy: aNode [ 
	
	parent replace: self with: aNode
]

{ #category : 'accessing' }
RiNode >> resolve: aRelativePath [ 
	
	^ self resolve: aRelativePath ifAbsent: [ NotFound signalFor: aRelativePath ]
]

{ #category : 'accessing' }
RiNode >> resolve: aRelativePath ifAbsent: aBlock [
	
	^ self resolve: aRelativePath ifPresent: [ :each | each ] ifAbsent: aBlock
]

{ #category : 'accessing' }
RiNode >> resolve: aRelativePath ifPresent: presentBlock ifAbsent: absentBlock [ 	
	| segments node |
	segments := aRelativePath segments.
	
	segments ifEmpty: [ ^ presentBlock value: self value ].
	
	node := childrenDictionary at: segments first ifAbsent: [^ absentBlock value ].
	
	^node
		resolve: (RelativePath withAll: segments allButFirst) 
		ifPresent: presentBlock
		ifAbsent: absentBlock
]

{ #category : 'accessing' }
RiNode >> rootNode [
	
	^ self parent rootNode
]

{ #category : 'enumerating' }
RiNode >> select: aBlock [

	| selectedChildren newNode |
	selectedChildren := self children collect: [ :childNode | 
		childNode select: aBlock ].
	
	((selectedChildren anySatisfy: [ :each | each isEmptyNode not ])
		or: [ aBlock value: self value ])
			ifFalse: [ ^ RiEmptyNode new ].
		
	newNode := self class value: self value.
	selectedChildren do: [ :e |
		e addTo: newNode ].
	^ newNode
]

{ #category : 'sorting' }
RiNode >> sortChildrenByKey [

	| sortedChildren |
	sortedChildren := SmallDictionary new.
	(childrenDictionary associations sorted: [ :association | association key asString ] ascending) do: [ :association | sortedChildren add: association ].
	childrenDictionary := sortedChildren
]

{ #category : 'evaluating' }
RiNode >> value [
	
	^ value
]

{ #category : 'evaluating' }
RiNode >> value: aValue [
 
	value := aValue
]

{ #category : 'accessing' }
RiNode >> withAllParentNodes [

	self hasParent ifFalse: [ ^ #() ].
	self parent hasParent ifFalse: [ ^ { self } ].
	^ self parent withAllParentNodes copyWith: self
]
