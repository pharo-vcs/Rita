"
I compare the selected commit with a commit the user pinned in the list of commits. I stay until the user removes the pin, and add a page to each single commit selected meanwhile, except the pinned commit itself.

## Variables

### Instance variables

- **sourceRiElement** (`RiElement`): the pinned commit, which is the base of the comparison.
"
Class {
	#name : 'RiPinDiffModel',
	#superclass : 'RiDiffModel',
	#instVars : [
		'sourceRiElement'
	],
	#category : 'Rita-UI-Models',
	#package : 'Rita-UI',
	#tag : 'Models'
}

{ #category : 'instance creation' }
RiPinDiffModel class >> sourceRiElement: aRiElement [

	^ self basicNew
		initializeWith: aRiElement;
		yourself
]

{ #category : 'accessing' }
RiPinDiffModel >> iceDiffFrom: targetRiElement showing: aRiUnchangedEntitiesScope [

	^ targetRiElement diffTo: sourceRiElement showing: aRiUnchangedEntitiesScope
]

{ #category : 'accessing' }
RiPinDiffModel >> icon [
	^ self iconNamed: #breakpoint
]

{ #category : 'accessing' }
RiPinDiffModel >> initializeWith: aRiElement [

	self initialize.
	sourceRiElement := aRiElement
]

{ #category : 'testing' }
RiPinDiffModel >> shouldCompareTo: aRiElement [
	^ sourceRiElement ~= aRiElement
]

{ #category : 'accessing' }
RiPinDiffModel >> sourceRiElement [
	^ sourceRiElement
]

{ #category : 'accessing' }
RiPinDiffModel >> title [
	^ 'Diff to Pin (', sourceRiElement shortId, ')'
]
