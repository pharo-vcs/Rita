"
I mark the commit a branch points to. A local branch and a remote branch of the same short name on the same commit share one mark, so I am local, remote, or both.

I know no object of the backend. To check my branch out, send `#checkoutBranch:` to the `RiRepository`.

## Variables

### Instance variables

- **shortname** (`String`): the name of the branch, without its remote.
- **isLocal** (`Boolean`): whether the branch is in the local clone.
- **remoteName** (`String`): the name of the remote that has the branch, or nil when the branch is only local.
"
Class {
	#name : 'RiBranchMark',
	#superclass : 'RiMark',
	#instVars : [
		'shortname',
		'isLocal',
		'remoteName'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'instance creation' }
RiBranchMark class >> shortname: aString [
	"Answer the mark of the branch named aString, without its remote. Tell it then where the branch is with #beLocal and #remoteName:."

	^ self new
		  shortname: aString;
		  yourself
]

{ #category : 'visiting' }
RiBranchMark >> accept: aVisitor [
	^ aVisitor visitBranchMark: self
]

{ #category : 'initialization' }
RiBranchMark >> beLocal [
	"Tell that the branch is in the local clone."

	isLocal := true
]

{ #category : 'accessing' }
RiBranchMark >> description [
	^ self shortname surroundedBySingleQuotes, ' branch'
]

{ #category : 'initialization' }
RiBranchMark >> initialize [

	super initialize.
	isLocal := false
]

{ #category : 'testing' }
RiBranchMark >> isBranchMark [
	^ true
]

{ #category : 'testing' }
RiBranchMark >> isLocal [

	^ isLocal
]

{ #category : 'testing' }
RiBranchMark >> isOnlyLocal [

	^ isLocal and: [ remoteName isNil ]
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
RiBranchMark >> remoteName [
	"Answer the name of the remote that has the branch, or nil when the branch is only local."

	^ remoteName
]

{ #category : 'accessing' }
RiBranchMark >> remoteName: aString [

	remoteName := aString
]

{ #category : 'accessing' }
RiBranchMark >> shortname [

	^ shortname
]

{ #category : 'initialization' }
RiBranchMark >> shortname: aString [

	shortname := aString
]
