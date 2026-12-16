Extension { #name : 'RiDefinition' }

{ #category : '*Rita-UI' }
RiDefinition >> ritaAsText [
	^ self ritaAsTextForTree0, ' · ', self ritaAsTextForTree1
]

{ #category : '*Rita-UI' }
RiDefinition >> ritaAsTextForPRConversation [
	^ self ritaAsText
]

{ #category : '*Rita-UI' }
RiDefinition >> ritaAsTextForTree0 [
	^ self name
]

{ #category : '*Rita-UI' }
RiDefinition >> ritaAsTextForTree1 [
	^ self ritaBasicAsText asString asText
]

{ #category : '*Rita-UI' }
RiDefinition >> ritaBasicAsText [
	"Answer the type of object to print in Rita. Assumes classes has Ri as prefix and Definition as suffix."

	^ (self class name
			allButFirst: 'Ri' size)
			allButLast: 'Definition' size
]
