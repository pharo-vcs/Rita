"
I mark the commit a branch points to. A local branch and a remote branch of the same short name on the same commit share one mark, so at least one of my two variables is set.

## Variables

### Instance variables

- **local** (`Object`): the local branch, as given by the backend, or nil when the branch is only on a remote.
- **remote** (`Object`): the remote branch, as given by the backend, or nil when the branch is only local.
"
Class {
	#name : 'RiBranchMark',
	#superclass : 'RiMark',
	#instVars : [
		'local',
		'remote'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'visiting' }
RiBranchMark >> accept: aVisitor [
	^ aVisitor visitBranchMark: self
]

{ #category : 'accessing' }
RiBranchMark >> description [
	^ self shortname surroundedBySingleQuotes, ' branch'
]

{ #category : 'testing' }
RiBranchMark >> isBranchMark [
	^ true
]

{ #category : 'testing' }
RiBranchMark >> isOnlyLocal [
	^ local isNotNil and: [ remote isNil ]
]

{ #category : 'accessing' }
RiBranchMark >> local [
	^ local
]

{ #category : 'accessing' }
RiBranchMark >> local: anObject [
	local := anObject
]

{ #category : 'printing' }
RiBranchMark >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: '(';
		nextPutAll: self shortname;
		nextPutAll: ')'
]

{ #category : 'accessing' }
RiBranchMark >> remote [
	^ remote
]

{ #category : 'accessing' }
RiBranchMark >> remote: anObject [
	remote := anObject
]

{ #category : 'accessing' }
RiBranchMark >> shortname [
	^ (local ifNil: [ remote ]) shortname "One of both must be not nil"
]
