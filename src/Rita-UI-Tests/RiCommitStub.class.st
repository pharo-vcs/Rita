"
I am a commit without git nor backend, that only knows its id. The tests of the presenters list me in a `RiMatchingRepositoryStub`.

## Variables

### Instance variables

- **id** (`String`): my id, which is also my short id.
"
Class {
	#name : 'RiCommitStub',
	#superclass : 'RiCommit',
	#instVars : [
		'id'
	],
	#category : 'Rita-UI-Tests-Spec2-Search',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Search'
}

{ #category : 'accessing' }
RiCommitStub >> ancestorIds [

	^ #(  )
]

{ #category : 'accessing' }
RiCommitStub >> author [

	^ RiSignature name: 'Author' email: 'author@example.org' dateAndTime: DateAndTime unixEpoch
]

{ #category : 'actions' }
RiCommitStub >> browseCode [
	"My repository cannot browse code."

	self shouldNotImplement
]

{ #category : 'accessing' }
RiCommitStub >> changedFilePaths [

	^ #(  )
]

{ #category : 'actions' }
RiCommitStub >> checkout [
	"My repository cannot check out."

	self shouldNotImplement
]

{ #category : 'accessing' }
RiCommitStub >> comment [

	^ ''
]

{ #category : 'accessing' }
RiCommitStub >> committer [

	^ self author
]

{ #category : 'accessing' }
RiCommitStub >> date [

	^ self author dateAndTime asDate
]

{ #category : 'accessing' }
RiCommitStub >> id [

	^ id
]

{ #category : 'accessing' }
RiCommitStub >> id: aString [

	id := aString
]

{ #category : 'accessing' }
RiCommitStub >> shortId [

	^ id
]
