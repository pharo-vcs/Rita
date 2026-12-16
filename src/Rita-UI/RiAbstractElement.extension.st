Extension { #name : 'RiAbstractElement' }

{ #category : '*Rita-UI' }
RiAbstractElement >> commitText [
	"Answer a text describing me to display in the UI."

	^ self subclassResponsibility
]

{ #category : '*Rita-UI' }
RiAbstractElement >> diffModelsWithPins: pinDiffModels [
	"Answer the diff models to show for me, given those of the commits the user pinned."

	^ self subclassResponsibility
]
