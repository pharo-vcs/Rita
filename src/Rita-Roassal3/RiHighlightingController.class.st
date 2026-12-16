"
I draw on the canvas of a diff the feedback of the tree: the outline of the selected node, the outlines of the hovered nodes, the temporary outline of the nodes just folded or unfolded, and a shadow over the unchecked nodes. When a hovered node moved or was renamed, I also draw an arrow from its former place to its new place. When a method is hovered, I also change the border of the methods of the diff that are polymorphic with it: those with the same selector. When no method is hovered, I do it for the selected one, whose border I change too.

I am an interaction added to every shape of a node, which lets me index the shapes by their node.

Instance variables:
- canvas: the canvas I draw on.
- shapeByModel: the shape of each drawn node.
- aesthetics: the colours and sizes to use.
- selectedIceNode: the selected node, or nil.
- primaryOutline: the outline of the selected node, or nil.
- secondaryOutlines: the outlines of the hovered nodes.
- shadowByIceNode: the shadow over each unchecked node.
- moveArrowShapes: the arrows between the places of the hovered moves.
- nodeByOperation: the nodes of the drawn tree, with their folded descendants, by their operation; built when first needed.
- methodNodesBySelector: the nodes of the methods of the drawn tree, with the folded ones, by their selector; built when first needed.
- originalBorderByShape: the border, or nil, that each shape with the polymorphic border had before, to give it back.
"
Class {
	#name : 'RiHighlightingController',
	#superclass : 'RSInteraction',
	#instVars : [
		'canvas',
		'shapeByModel',
		'aesthetics',
		'primaryOutline',
		'secondaryOutlines',
		'shadowByIceNode',
		'moveArrowShapes',
		'nodeByOperation',
		'methodNodesBySelector',
		'originalBorderByShape',
		'selectedIceNode'
	],
	#category : 'Rita-Roassal3-Interactions',
	#package : 'Rita-Roassal3',
	#tag : 'Interactions'
}

{ #category : 'instance creation' }
RiHighlightingController class >> canvas: aRSCanvas aesthetics: aRiAestheticsModel [
	^ self basicNew
		initializeWithCanvas: aRSCanvas aesthetics: aRiAestheticsModel;
		yourself
]

{ #category : 'private' }
RiHighlightingController >> addArrowFrom: aShape to: anotherShape color: aColor [
	"Draw the arrow on top of the canvas, since the shapes may be inside different composites. The arrow is a plain line between fixed points: a line attached to shapes subscribes to them, so the mouse would hover them instead of the shape under the arrow, which would then lose and regain the hover at each move."

	| attachedLine arrow |
	attachedLine := RSLine new
		                from: (self newBoxCovering: aShape);
		                to: (self newBoxCovering: anotherShape);
		                attachPoint: RSBorderAttachPoint new;
		                yourself.
	attachedLine update.
	arrow := RSLine new
		         startPoint: attachedLine startPoint;
		         endPoint: attachedLine endPoint;
		         color: aColor;
		         width: aesthetics outlineSize / 2;
		         markerEnd: (RSShapeFactory arrow
			          size: aesthetics widthForMethod;
			          color: aColor;
			          yourself);
		         yourself.
	canvas add: arrow.
	moveArrowShapes add: arrow
]

{ #category : 'private' }
RiHighlightingController >> addMoveArrowFor: iceNode [
	"When iceNode is either place of an entity that moved or was renamed, draw an arrow from its former place to its new place, in the colour of the move."

	| move originShape moveShape |
	(iceNode value isMove or: [ iceNode value isMoveOrigin ]) ifFalse: [ ^ self ].
	move := iceNode value isMove ifTrue: [ iceNode value ] ifFalse: [ iceNode value destination ].
	originShape := self shapeShowing: move origin.
	moveShape := self shapeShowing: move.
	(originShape isNil or: [ moveShape isNil or: [ originShape == moveShape ] ]) ifTrue: [ ^ self ].
	self addArrowFrom: originShape to: moveShape color: (aesthetics fillColorFor: (self nodeByOperation at: move))
]

{ #category : 'private' }
RiHighlightingController >> addPolymorphicBordersFor: iceNode [
	"When iceNode is a method, change the border of the other methods of the diff with the same selector. One that is not drawn, because a parent is folded, is shown by the border of its closest drawn parent. The selected method gets the border too when there are such methods, but a method that is only hovered does not."

	| polymorphicNodes ownShape shapes |
	polymorphicNodes := self polymorphicNodesOf: iceNode.
	polymorphicNodes ifEmpty: [ ^ self ].
	ownShape := self shapeShowing: iceNode value.
	shapes := polymorphicNodes collect: [ :node | self shapeShowing: node value ] as: IdentitySet.
	iceNode == selectedIceNode ifTrue: [ shapes add: ownShape ] ifFalse: [ shapes remove: ownShape ifAbsent: [ ] ].
	shapes select: [ :shape | shape isNotNil ] thenDo: [ :shape |
		originalBorderByShape at: shape ifAbsentPut: [ shape border ].
		shape border: aesthetics polymorphicBorder ]
]

{ #category : 'private' }
RiHighlightingController >> addPrimaryOutlineTo: aRSShape [

	aRSShape parent ifNil: [ ^self ]. "Race"

	"Primary outline has precedence"
	self removeSecondaryOutlines.
	
	primaryOutline := RSBox new
		model: aRSShape;
		border: (RSBorder new 
				joinMiter;
				color: aesthetics outlineColor;
				width: aesthetics outlineSize;
				yourself);
		noPaint;
		extent: aRSShape extent + aesthetics outlineSize;
		position: aRSShape position;
		yourself.

	"Follow any movement of the target shape"
	aRSShape announcer weak
		when: RSPositionChangedEvent
		send: #ritaUpdatePositionFromModelShape
		to: primaryOutline.

	aRSShape parent add: primaryOutline.
	primaryOutline pushBack.

"	camera := canvas camera.
	canvasRect := Rectangle
		rsCenter: camera position
		extent: canvas extent / camera scale.
	(canvasRect intersects: lastOutline encompassingRectangle) ifTrue: [ ^ self].
	
	camera translateTo: lastOutline positionInCanvas."
	


]

{ #category : 'private' }
RiHighlightingController >> addSecondaryOutlineTo: aRSShape [

	| newOutline |
	self flag: #todo. "Race..."
	aRSShape parent ifNil: [ ^ self ].

	"Primary outline has precedence"
	(primaryOutline isNotNil and: [ primaryOutline model == aRSShape ]) ifTrue: [ ^ self ].

	newOutline := RSBox new
		              model: aRSShape;
		              border: (RSBorder new
			               joinMiter;
			               color: aesthetics outlineColor;
			               width: aesthetics outlineSize + 3;
			               yourself);
		              noPaint;
		              extent: aRSShape extent + aesthetics outlineSize;
		              position: aRSShape position;
		              yourself.

	"Follow any movement of the target shape"
	aRSShape announcer weak when: RSPositionChangedEvent send: #ritaUpdatePositionFromModelShape to: newOutline.
	"	aRSShape removeInteractionIfPresent: RSLocation.
	RSLocation new stick: newOutline on: aRSShape."

	aRSShape parent add: newOutline.
	newOutline pushBack.

	secondaryOutlines add: newOutline
]

{ #category : 'private' }
RiHighlightingController >> addTempraryOutlineTo: aRSShape border: aRSBorder [ 

	| newOutline |
	newOutline := RSBox new
		model: aRSShape;
		extent: aRSShape extent + aesthetics outlineSize;
		position: aRSShape position;
		border: aRSBorder;
		noPaint;
		yourself.

	"Follow any movement of the target shape"
	aRSShape announcer weak
		when: RSPositionChangedEvent
		send: #ritaUpdatePositionFromModelShape
		to: newOutline.

	aRSShape parent add: newOutline.
	newOutline pushBack.

	^ newOutline
]

{ #category : 'private' }
RiHighlightingController >> ensureAddShadowLayerOver: aRSShape [

	shadowByIceNode at: aRSShape model ifAbsentPut: [
		| shadow |
		shadow := RSBox new
			          model: aRSShape;
			          color: (aesthetics backgroundColor alpha: 0.75);
			          extent: aRSShape extent + aesthetics outlineSize;
			          position: aRSShape position;
			          yourself.

		"Follow any movement of the target shape, such as the packing of the canvas when its size changes"
		aRSShape announcer weak when: RSPositionChangedEvent send: #ritaUpdatePositionFromModelShape to: shadow.

		aRSShape parent add: shadow.
		shadow ]
]

{ #category : 'private' }
RiHighlightingController >> ensureAddShadowLayerOverAll: iceNodes [ 
	iceNodes do: [ :each |
		shapeByModel at: each ifPresent: [ :shape |
			self ensureAddShadowLayerOver: shape ] ].
	canvas signalUpdate.

]

{ #category : 'private' }
RiHighlightingController >> ensureRemoveShadowLayerFrom: aShape [
	shadowByIceNode
		at: aShape
		ifPresent: [ :shadowShape | 
			shadowShape remove.
			shadowByIceNode removeKey: aShape ]
]

{ #category : 'private' }
RiHighlightingController >> ensureRemoveShadowLayerFromAll: iceNodes [ 
	iceNodes do: [ :each |
		shapeByModel at: each ifPresent: [ :shape |
			self ensureRemoveShadowLayerFrom: shape ] ].
	canvas signalUpdate.

]

{ #category : 'private' }
RiHighlightingController >> fitPrimaryOutline [
	"Fit the outline of the selected node around its shape again. The extent of a shape includes its border, so the thicker border of the polymorphic methods would hide the outline."

	primaryOutline ifNil: [ ^ self ].
	primaryOutline
		extent: primaryOutline model extent + aesthetics outlineSize;
		position: primaryOutline model position
]

{ #category : 'initialization' }
RiHighlightingController >> initializeWithCanvas: aRSCanvas aesthetics: aRiAestheticsModel [

	self initialize.
	canvas := aRSCanvas.
	aesthetics := aRiAestheticsModel.
	shapeByModel := IdentityDictionary new.
	originalBorderByShape := IdentityDictionary new.
	moveArrowShapes := OrderedCollection new.
	self resetShadowByIceNode.
	self resetSecondaryOutlines
]

{ #category : 'private' }
RiHighlightingController >> methodNodesBySelector [
	"Answer the nodes of the methods of the drawn tree by their selector. The former places of the moved methods are left out, since the method is no longer there."

	^ methodNodesBySelector ifNil: [
		  methodNodesBySelector := Dictionary new.
		  self nodeByOperation valuesDo: [ :node | (self showsMethod: node) ifTrue: [ (methodNodesBySelector at: node definition selector asSymbol ifAbsentPut: [ OrderedCollection new ]) add: node ] ].
		  methodNodesBySelector ]
]

{ #category : 'private' }
RiHighlightingController >> newBoxCovering: aShape [

	| rectangle |
	rectangle := aShape globalEncompassingRectangle.
	^ RSBox new
		  noPaint;
		  extent: rectangle extent;
		  position: rectangle center;
		  yourself
]

{ #category : 'private' }
RiHighlightingController >> nodeByOperation [
	"Answer the nodes of the drawn tree and their descendants by their operation. The canvas is rebuilt, with a new controller, when the tree changes, so this does not need to be updated."

	^ nodeByOperation ifNil: [
		  nodeByOperation := IdentityDictionary new.
		  shapeByModel keysDo: [ :node | node withAllChildrenDo: [ :each | nodeByOperation at: each value ifAbsentPut: [ each ] ] ].
		  nodeByOperation ]
]

{ #category : 'hooks' }
RiHighlightingController >> onShape: aRSShape [
	^ shapeByModel at: aRSShape model put: aRSShape
]

{ #category : 'private' }
RiHighlightingController >> polymorphicNodesOf: iceNode [
	"Answer the nodes of the other methods of the diff with the selector of iceNode, none when iceNode is not a method."

	(self showsMethod: iceNode) ifFalse: [ ^ #(  ) ].
	^ (self methodNodesBySelector at: iceNode definition selector asSymbol ifAbsent: [ ^ #(  ) ]) reject: [ :node | node == iceNode ]
]

{ #category : 'private' }
RiHighlightingController >> removePrimaryOutline [
	primaryOutline ifNotNil: [
		primaryOutline remove.
		primaryOutline := nil ]
]

{ #category : 'private' }
RiHighlightingController >> removeSecondaryOutlines [

	secondaryOutlines do: #remove.
	moveArrowShapes do: #remove.
	moveArrowShapes := OrderedCollection new.
	self resetSecondaryOutlines
]

{ #category : 'private' }
RiHighlightingController >> resetSecondaryOutlines [
	secondaryOutlines := OrderedCollection new
]

{ #category : 'initialization' }
RiHighlightingController >> resetShadowByIceNode [
	shadowByIceNode := IdentityDictionary new
]

{ #category : 'private' }
RiHighlightingController >> restoreBorders [
	"Give back their border to the shapes with the polymorphic one."

	originalBorderByShape keysAndValuesDo: [ :shape :border | shape border: border ].
	originalBorderByShape := IdentityDictionary new
]

{ #category : 'public' }
RiHighlightingController >> setPrimaryOutlineTo: anIceNode [
	"Outline the shape of anIceNode, the selected one, and change the border of the methods polymorphic with it until another node is selected. With nil, nothing is selected."

	selectedIceNode := anIceNode.
	self removePrimaryOutline.
	shapeByModel at: anIceNode ifPresent: [ :shape | self addPrimaryOutlineTo: shape ].
	self updatePolymorphicBordersFor: #(  ).
	canvas signalUpdate
]

{ #category : 'public' }
RiHighlightingController >> setSecondaryOutlineToAll: aCollection [
	"Outline the shapes of the nodes of aCollection, the hovered ones, and change the border of the methods polymorphic with them. Draw an arrow from the former place to the new place of those that moved or were renamed."

	self removeSecondaryOutlines.
	aCollection do: [ :each | shapeByModel at: each ifPresent: [ :shape | self addSecondaryOutlineTo: shape ] ].
	self updatePolymorphicBordersFor: aCollection.
	aCollection do: [ :each | self addMoveArrowFor: each ].
	canvas signalUpdate
]

{ #category : 'public' }
RiHighlightingController >> setShadowedIceNodes: iceNodes [
	shadowByIceNode valuesDo: [ :each | each remove ].
	self resetShadowByIceNode.
	self ensureAddShadowLayerOverAll: iceNodes.
]

{ #category : 'public' }
RiHighlightingController >> setTempraryOutlineToAll: aCollection [

	| border outlines |
	border := RSBorder new
		          joinMiter;
		          color: aesthetics temporaryOutlineColor;
		          width: aesthetics outlineSize * 2;
		          yourself.

	self flag: #todo. "Why I had to check for nil?"
	outlines := aCollection select: [ :each | each parent isNotNil ] thenCollect: [ :each | self addTempraryOutlineTo: each border: border ].

	(canvas newAnimation
		 duration: 1.5 seconds;
		 from: 1.0;
		 to: 0.0;
		 onStepDo: [ :t | border color: (aesthetics temporaryOutlineColor alpha: t) ]) when: RSAnimationEndEvent do: [ UIManager default defer: [ outlines do: #remove ] ] for: self
]

{ #category : 'private' }
RiHighlightingController >> shapeShowing: anOperation [
	"Answer the shape of the node of anOperation, or, when this node is not drawn because a parent is folded, the shape of its closest drawn parent."

	| node |
	node := self nodeByOperation at: anOperation ifAbsent: [ ^ nil ].
	node withAllParentNodes reverseDo: [ :each | shapeByModel at: each ifPresent: [ :shape | ^ shape ] ].
	^ nil
]

{ #category : 'public' }
RiHighlightingController >> shapesOf: iceNodes [
	"Answer the drawn shapes of iceNodes, at any depth in the canvas."

	^ iceNodes collect: [ :each | shapeByModel at: each ifAbsent: [ nil ] ] thenSelect: [ :each | each isNotNil ]
]

{ #category : 'testing' }
RiHighlightingController >> showsMethod: iceNode [
	"Answer whether iceNode is a method, and not the place a method left."

	^ iceNode definition isMethodDefinition and: [ iceNode value isMoveOrigin not ]
]

{ #category : 'private' }
RiHighlightingController >> updatePolymorphicBordersFor: hoveredIceNodes [
	"Show the methods polymorphic with the hovered methods, or with the selected node when no method is hovered. Both are never shown together, since their borders look the same."

	| hoveredMethods |
	self restoreBorders.
	hoveredMethods := hoveredIceNodes select: [ :node | self showsMethod: node ].
	hoveredMethods do: [ :node | self addPolymorphicBordersFor: node ].
	(hoveredMethods isEmpty and: [ selectedIceNode isNotNil ]) ifTrue: [ self addPolymorphicBordersFor: selectedIceNode ].
	self fitPrimaryOutline
]
