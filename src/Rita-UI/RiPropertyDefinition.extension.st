Extension { #name : 'RiPropertyDefinition' }

{ #category : '*Rita-UI' }
RiPropertyDefinition >> ritaAsTextForTree0 [

	^ self name = 'superclassName'
		  ifTrue: [ 'superclass' ]
		  ifFalse: [ self name ]
]

{ #category : '*Rita-UI' }
RiPropertyDefinition >> ritaAsTextForTree1 [

	^ super ritaAsTextForTree1, ' of ', self containerIceDefinition ritaBasicAsText
]
