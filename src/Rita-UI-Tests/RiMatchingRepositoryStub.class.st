"
I am a repository that answers the commits I was given, in place of a real `RiRepository`. I let the tests of `RiRepositoryCommitsPresenter` run a search without any git repository.

I answer only the messages that the presenter sends while it searches. When I was told to fail, `commitsMatching:` signals the given error instead of answering.

## Variables

### Instance variables

- **results** (`Collection`): the commits answered by `commitsMatching:`.
- **fail** (`Error`): the error signaled by `commitsMatching:`. It is `nil` when the search must succeed.
"
Class {
	#name : 'RiMatchingRepositoryStub',
	#superclass : 'Object',
	#instVars : [
		'results',
		'fail'
	],
	#category : 'Rita-UI-Tests-Spec2-Search',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Search'
}

{ #category : 'searching' }
RiMatchingRepositoryStub >> commitsMatching: aRiCommitSearch [

	fail ifNotNil: [ :error | error signal ].
	^ results
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> elements [

	^ #(  )
]

{ #category : 'processing' }
RiMatchingRepositoryStub >> ensureProcessed [

	
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> failWith: anError [

	fail := anError
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> name [

	^ 'Stub'
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> results: aCollection [

	results := aCollection
]
