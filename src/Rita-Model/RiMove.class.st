"
I am an entity that moved: a class or a trait to another package, a method or a variable to another class, a file to another directory. I stand at the new place, and `RiMoveDetector` made me from an addition there and a removal at the former place.

Like a `RiModification`, I compare my old definition, the one at the former place, with my new one, and the children of my node compare the old contents with the new: a class that moved shows only what changed inside it.

The former place keeps a node too, whose value is my `#origin`, a `RiMoveOrigin`, so that a user can see where I come from. A `RiRename` that stayed in the same parent has none: its old name is dropped from the tree, since it would stand at the same place.

Instance variables:
- origin: the `RiMoveOrigin` at my former place, or nil for a rename in the same parent.
- originContainerName: the name of the container I was in, such as the package of a class or the class of a method.
"
Class {
	#name : 'RiMove',
	#superclass : 'RiModification',
	#instVars : [
		'origin',
		'originContainerName'
	],
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiMove >> accept: aVisitor [

	^ aVisitor visitMove: self
]

{ #category : 'testing' }
RiMove >> hasContentChanges [
	"Answer whether my definition changed beyond its place or its name."

	^ self oldContents ~= self newContents
]

{ #category : 'accessing' }
RiMove >> icon [

	^ self iconNamed: #forward
]

{ #category : 'testing' }
RiMove >> isModification [
	"I am not shown as a modification: my own colour tells that I moved."

	^ false
]

{ #category : 'testing' }
RiMove >> isMove [

	^ true
]

{ #category : 'printing' }
RiMove >> moveDescription [
	"Answer where I come from, such as 'moved from Rita-UI'."

	^ 'moved from ' , originContainerName
]

{ #category : 'accessing' }
RiMove >> origin [

	^ origin
]

{ #category : 'accessing' }
RiMove >> origin: aMoveOrigin [

	origin := aMoveOrigin
]

{ #category : 'accessing' }
RiMove >> originContainerName [

	^ originContainerName
]

{ #category : 'accessing' }
RiMove >> originContainerName: aString [

	originContainerName := aString
]
