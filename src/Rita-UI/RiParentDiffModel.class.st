"
I compare a commit with its first parent. This is the page that is always there when a single commit with a parent is selected.

## Variables

### Instance variables

- **parentRiElement** (`RiElement`): the parent, which is the base of the comparison.
"
Class {
	#name : 'RiParentDiffModel',
	#superclass : 'RiDiffModel',
	#instVars : [
		'parentRiElement'
	],
	#category : 'Rita-UI-Models',
	#package : 'Rita-UI',
	#tag : 'Models'
}

{ #category : 'instance creation' }
RiParentDiffModel class >> parentRiElement: aRiCommit [
	^ self basicNew
		initializeWithParentRiElement: aRiCommit;
		yourself
]

{ #category : 'accessing' }
RiParentDiffModel >> iceDiffFrom: targetRiElement showing: aRiUnchangedEntitiesScope [

	^ targetRiElement diffTo: parentRiElement showing: aRiUnchangedEntitiesScope
]

{ #category : 'accessing' }
RiParentDiffModel >> icon [
	^ self iconNamed: #diff
]

{ #category : 'accessing' }
RiParentDiffModel >> initializeWithParentRiElement: aRiCommit [
	self initialize.
	parentRiElement := aRiCommit
]

{ #category : 'testing' }
RiParentDiffModel >> shouldCompareTo: aRiCommit [ 
	^ true
]

{ #category : 'accessing' }
RiParentDiffModel >> title [
	^ 'Diff to Parent ({1})' format: { parentRiElement shortId } 
]
