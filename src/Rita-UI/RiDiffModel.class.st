Class {
	#name : 'RiDiffModel',
	#superclass : 'Object',
	#category : 'Rita-UI-Models',
	#package : 'Rita-UI',
	#tag : 'Models'
}

{ #category : 'accessing' }
RiDiffModel >> iceDiffFrom: targetRiElement showing: aRiUnchangedEntitiesScope [
	"Answer the RiceDiff of my page, from targetRiElement, with the entities without changes aRiUnchangedEntitiesScope chooses."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiDiffModel >> icon [
	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiDiffModel >> shouldCompareTo: aRiCommit [ 
	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiDiffModel >> title [
	^ self subclassResponsibility
]
