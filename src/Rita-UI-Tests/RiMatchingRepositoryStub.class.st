"
I am a repository without git nor backend, that answers the commits I was given. I let the tests of the presenters run a search, and check what the UI does with a backend that offers nothing more than the default hooks of `RiRepository`.

When I was told to fail, `commitsMatching:` signals the given error instead of answering.

## Variables

### Instance variables

- **results** (`Collection`): the commits answered by `commitsMatching:`.
- **fail** (`Error`): the error signaled by `commitsMatching:`. It is `nil` when the search must succeed.
"
Class {
	#name : 'RiMatchingRepositoryStub',
	#superclass : 'RiRepository',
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
RiMatchingRepositoryStub >> elementMarks [

	^ #(  )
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
