Extension { #name : 'RiVariableDefinition' }

{ #category : '*Rita-UI' }
RiVariableDefinition >> ritaAsTextForTree0 [

	^ name
]

{ #category : '*Rita-UI' }
RiVariableDefinition >> ritaBasicAsText [
	^ self typeToShow = 'instance'
		ifTrue: [ 'Variable' ]
		ifFalse: [ self typeToShow capitalized , ' Variable' ]
]
