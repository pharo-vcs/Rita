"
I am a modification in a tree. I contain the definition I'm changing (right) and the new (left) version of the definition. I know what is the icon for modification and how to calculate a conflict with other operations.

## Variables

### Instance variables

- **oldDefinition** (`RiDefinition`): the definition before the change. The one after the change is in the variable `definition` of my superclass.
"
Class {
	#name : 'RiModification',
	#superclass : 'RiOperation',
	#instVars : [
		'oldDefinition'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiModification class >> newDefinition: newDefinition oldDefinition: oldDefinition [

	^ self new
		  definition: newDefinition;
		  oldDefinition: oldDefinition;
		  yourself
]

{ #category : 'comparing' }
RiModification >> = anotherOperation [

	^ super = anotherOperation and: [ oldDefinition = anotherOperation oldDefinition ]
]

{ #category : 'visiting' }
RiModification >> accept: aVisitor [
	
	^ aVisitor visitModification: self
]

{ #category : 'accessing' }
RiModification >> description [
	^ definition key asString,
			(self isOnlyLowImpact
				ifTrue: [ ' [low impact] ' ]
				ifFalse: [ '' ])
]

{ #category : 'accessing' }
RiModification >> icon [
	
	^ self iconNamed: #changeUpdate
]

{ #category : 'operations' }
RiModification >> inverse [

	^ self class newDefinition: oldDefinition oldDefinition: definition
]

{ #category : 'testing' }
RiModification >> isModification [
	
	^ true
]

{ #category : 'testing' }
RiModification >> isOnlyLowImpact [
	^ definition isLowImpactAppliedTo: oldDefinition 
]

{ #category : 'accessing' }
RiModification >> newContents [

	^ definition contents
]

{ #category : 'accessing' }
RiModification >> oldContents [

	^ oldDefinition contents
]

{ #category : 'accessing' }
RiModification >> oldDefinition [
	
	^ oldDefinition
]

{ #category : 'accessing' }
RiModification >> oldDefinition: aDefinition [

	oldDefinition := aDefinition
]
