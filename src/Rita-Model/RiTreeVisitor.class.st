"
I am a basic visitor of the trees of `RiNode`.
"
Class {
	#name : 'RiTreeVisitor',
	#superclass : 'Object',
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

	^ anIceNode value accept: self
]
