"
I am a modification in a tree. I contain the definition I'm changing (right) and the new (left) version of the definition. I know what is the icon for modification and how to calculate a conflict with other operations.
"
Class {
	#name : 'RiceModification',
	#superclass : 'RiceOperation',
	#instVars : [
		'oldDefinition'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiceModification class >> newDefinition: newDefinition oldDefinition: oldDefinition [

	^ self new
		  definition: newDefinition;
		  oldDefinition: oldDefinition;
		  yourself
]

{ #category : 'comparing' }
RiceModification >> = anotherOperation [

	^ super = anotherOperation and: [ oldDefinition = anotherOperation oldDefinition ]
]

{ #category : 'visiting' }
RiceModification >> accept: aVisitor [
	
	^ aVisitor visitModification: self
]

{ #category : 'accessing' }
RiceModification >> description [
	^ definition key asString,
			(self isOnlyLowImpact
				ifTrue: [ ' [low impact] ' ]
				ifFalse: [ '' ])
]

{ #category : 'as yet unclassified' }
RiceModification >> icon [
	
	^ self iconNamed: #changeUpdate
]

{ #category : 'operations' }
RiceModification >> inverse [

	^ self class newDefinition: oldDefinition oldDefinition: definition
]

{ #category : 'testing' }
RiceModification >> isModification [
	
	^ true
]

{ #category : 'testing' }
RiceModification >> isOnlyLowImpact [
	^ definition isLowImpactAppliedTo: oldDefinition 
]

{ #category : 'accessing' }
RiceModification >> newContents [

	^ definition contents
]

{ #category : 'accessing' }
RiceModification >> oldContents [

	^ oldDefinition contents
]

{ #category : 'accessing' }
RiceModification >> oldDefinition [
	
	^ oldDefinition
]

{ #category : 'accessing' }
RiceModification >> oldDefinition: aDefinition [

	oldDefinition := aDefinition
]
