"
I represent a commit, independently if it's already pushed to a remote or only local. I am the generic part: a subclass reads a concrete backend, such as RiceCommit, and implements the accessors that answer the id, the comment, the date, the ids of the ancestors, and the author and the committer, two RiSignature.

A backend that can load code in the image or browse it also implements #checkout and #browseCode, and its repository tells so with #canCheckout and #canBrowseCode.

## Variables

### Instance variables

- **ancestors** (`Array of RiCommit`): the parents of the commit. The first one is the base of its diff.
- **children** (`Array of RiCommit`): the commits that have me as parent.
- **repository** (`RiRepository`): the repository I belong to.
"
Class {
	#name : 'RiCommit',
	#superclass : 'RiElement',
	#instVars : [
		'ancestors',
		'children',
		'repository'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'testing' }
RiCommit class >> isAbstract [

	^ self == RiCommit
]

{ #category : 'accessing' }
RiCommit >> addAncestor: aRiElement [
	ancestors := ancestors copyWith: aRiElement
]

{ #category : 'accessing' }
RiCommit >> addChildren: aRiElement [
	children := children copyWith: aRiElement
]

{ #category : 'accessing' }
RiCommit >> ancestorIds [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiCommit >> ancestors [
	^ ancestors
]

{ #category : 'accessing' }
RiCommit >> authorEmail [

	^ self author email
]

{ #category : 'accessing' }
RiCommit >> authorName [

	^ self author name
]

{ #category : 'actions' }
RiCommit >> browseCode [
	"Open a code browser on the code of the project at this commit. Only sent when RiRepository>>#canBrowseCode."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiCommit >> changedFilePaths [
	"Answer the paths of the files that I change compared to my first parent. The root commit has no parent and changes none."

	^ self subclassResponsibility
]

{ #category : 'actions' }
RiCommit >> checkout [
	"Load me in the image. Only sent when RiRepository>>#canCheckout."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiCommit >> children [
	^ children
]

{ #category : 'accessing' }
RiCommit >> committer [
	"Answer the RiSignature of the person who committed me."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiCommit >> committerEmail [

	^ self committer email
]

{ #category : 'accessing' }
RiCommit >> date [
	"Answer my Date."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiCommit >> dateAndTime [
	"Answer my date as the text to show in the list of commits."

	^ RiDatePrinter new stringFor: self date
]

{ #category : 'API - changes' }
RiCommit >> diffToParent [
	
	^ self diffTo: ancestors first
]

{ #category : 'initialization' }
RiCommit >> initializeWithRepository: aRiRepository [

	self initialize.
	repository := aRiRepository.
	children := #(  ).
	ancestors := #(  )
]

{ #category : 'printing' }
RiCommit >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: '(';
		nextPutAll: self shortId asString;
		nextPutAll: ')'
]

{ #category : 'accessing' }
RiCommit >> repository [
	^ repository
]

{ #category : 'accessing' }
RiCommit >> repository: anObject [
	repository := anObject
]

{ #category : 'accessing' }
RiCommit >> shortDescription [
	^ ' ' join: { self shortId. self comment printStringLimitedTo: 50. self dateAndTime }
]
