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
RiCommitStub >> author [

	^ RiSignature name: 'Author' email: 'author@example.org' dateAndTime: DateAndTime unixEpoch
]

{ #category : 'accessing' }
RiCommitStub >> comment [

	^ ''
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
