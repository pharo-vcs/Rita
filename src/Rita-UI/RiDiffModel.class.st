"
I represent one page of diff of the selected commits: what they are compared to, and the title and icon of the page. My subclasses choose the base of the comparison: the parent commit, a pinned commit, or the start of a range of commits.

## Life cycle

1. `RiElement>>#diffModelsWithPins:` and `RiCompositeElement>>#diffModelsWithPins:` choose the models that apply to the selection. The models of the pins are kept from one selection to the next, the others are created each time.
2. `RiRepositoryPresenter` opens a page for each of them, and asks them for the `RiDiff` to show with `#iceDiffFrom:showing:`.
"
Class {
	#name : 'RiDiffModel',
	#superclass : 'Object',
	#category : 'Rita-UI-Models',
	#package : 'Rita-UI',
	#tag : 'Models'
}

{ #category : 'testing' }
RiDiffModel class >> isAbstract [

	^ self == RiDiffModel
]

{ #category : 'accessing' }
RiDiffModel >> iceDiffFrom: targetRiElement showing: aRiUnchangedEntitiesScope [
	"Answer the RiDiff of my page, from targetRiElement, with the entities without changes aRiUnchangedEntitiesScope chooses."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiDiffModel >> icon [
	^ self subclassResponsibility
]

{ #category : 'testing' }
RiDiffModel >> shouldCompareTo: aRiCommit [ 
	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiDiffModel >> title [
	^ self subclassResponsibility
]
