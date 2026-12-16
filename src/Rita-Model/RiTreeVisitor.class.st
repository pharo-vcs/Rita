"
I am a basic visitor of the trees of `RiNode`. I keep the node I visit while its operation is visited.

## Variables

### Instance variables

- **currentNode** (`RiNode`): the node whose operation is being visited. Not read for now.
"
Class {
	#name : 'RiTreeVisitor',
	#superclass : 'Object',
	#instVars : [
		'currentNode'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiTreeVisitor >> visitChildrenOf: anIceNode [ 
	
	anIceNode childrenDo: [ :each | each accept: self ]
]

{ #category : 'visiting' }
RiTreeVisitor >> visitEmptyNode: anIceEmptyNode [ 
	
	"Do nothing by default"
]

{ #category : 'visiting' }
RiTreeVisitor >> visitTreeNode: anIceNode [
	
	self withNode: anIceNode do: [ 
		^ anIceNode value accept: self ]
]

{ #category : 'visiting' }
RiTreeVisitor >> withNode: anIceNode do: aBlockClosure [ 
	
	| previousNode |
	previousNode := currentNode.
	currentNode := anIceNode.
	aBlockClosure ensure: [ 
		currentNode := previousNode ]
]
