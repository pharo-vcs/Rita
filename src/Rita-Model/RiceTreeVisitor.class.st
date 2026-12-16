"
I am a basic visitor of the trees of `RiceNode`. I keep the node I visit while its operation is visited.
"
Class {
	#name : 'RiceTreeVisitor',
	#superclass : 'Object',
	#instVars : [
		'currentNode'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiceTreeVisitor >> visitChildrenOf: anIceNode [ 
	
	anIceNode childrenDo: [ :each | each accept: self ]
]

{ #category : 'visiting' }
RiceTreeVisitor >> visitEmptyNode: anIceEmptyNode [ 
	
	"Do nothing by default"
]

{ #category : 'visiting' }
RiceTreeVisitor >> visitTreeNode: anIceNode [
	
	self withNode: anIceNode do: [ 
		^ anIceNode value accept: self ]
]

{ #category : 'visiting' }
RiceTreeVisitor >> withNode: anIceNode do: aBlockClosure [ 
	
	| previousNode |
	previousNode := currentNode.
	currentNode := anIceNode.
	aBlockClosure ensure: [ 
		currentNode := previousNode ]
]
