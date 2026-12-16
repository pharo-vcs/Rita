Extension { #name : 'RiMethodDefinition' }

{ #category : '*Rita-UI' }
RiMethodDefinition >> linesOfCode [
	^ sourceCode lineCount
]

{ #category : '*Rita-UI' }
RiMethodDefinition >> ritaBasicAsText [

	^ (classIsMeta
		ifTrue: [ 'Class ' ]
		ifFalse: [ '' ]) asText allBold, super ritaBasicAsText
]
