"
I am a repository without git nor backend, that answers the commits I was given. I let the tests of the presenters run a search, refresh the uncommitted changes, and check what the UI does with a backend that offers nothing more than the default hooks of `RiRepository`.

When I was told to fail, `commitsMatching:` signals the given error instead of answering.

## Variables

### Instance variables

- **results** (`Collection`): the commits answered by `commitsMatching:`.
- **fail** (`Error`): the error signaled by `commitsMatching:`. It is `nil` when the search must succeed.
- **elementsOfNextRefresh** (`Collection`): the elements I have after `refreshUncommittedElements`. It is `nil` when my elements must not change.
- **supportsUncommittedChanges** (`Boolean`): false by default, as for any backend.
- **isFollowed** (`Boolean`): true between `followModifications` and `stopFollowingModifications`.
"
Class {
	#name : 'RiMatchingRepositoryStub',
	#superclass : 'RiRepository',
	#instVars : [
		'results',
		'fail',
		'elementsOfNextRefresh',
		'supportsUncommittedChanges',
		'isFollowed'
	],
	#category : 'Rita-UI-Tests-Spec2-Search',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Search'
}

{ #category : 'actions' }
RiMatchingRepositoryStub >> browseCode [
	"The UI must not send me: #canBrowseCode is false."

	self shouldNotImplement
]

{ #category : 'actions' }
RiMatchingRepositoryStub >> checkoutBranch: aRiBranchMark [
	"The UI must not send me: #canCheckout is false."

	self shouldNotImplement
]

{ #category : 'searching' }
RiMatchingRepositoryStub >> commitsMatching: aRiCommitSearch [

	fail ifNotNil: [ :error | error signal ].
	^ results
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> description [

	^ self name
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> elementMarks [

	^ #(  )
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> elements: aCollection [

	elements := aCollection
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> elementsOfNextRefresh: aCollection [

	elementsOfNextRefresh := aCollection
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> failWith: anError [

	fail := anError
]

{ #category : 'actions' }
RiMatchingRepositoryStub >> fetch [
	"I have no remote."

	
]

{ #category : 'processing' }
RiMatchingRepositoryStub >> followModifications [

	isFollowed := true
]

{ #category : 'initialization' }
RiMatchingRepositoryStub >> initialize [

	super initialize.
	elements := #(  ).
	supportsUncommittedChanges := false.
	isFollowed := false
]

{ #category : 'testing' }
RiMatchingRepositoryStub >> isFollowed [

	^ isFollowed
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> name [

	^ 'Stub'
]

{ #category : 'diffing' }
RiMatchingRepositoryStub >> newDiffFrom: aSourceRiElement to: aTargetRiElement [
	"Answer a diff without any change."

	^ RiceDiff new
		  diffTree: (RiceNode value: (RiceNoModification definition: RiceRootDefinition new));
		  yourself
]

{ #category : 'diffing' }
RiMatchingRepositoryStub >> newDiffFrom: aSourceRiElement to: aTargetRiElement showing: aRiUnchangedEntitiesScope [

	^ self newDiffFrom: aSourceRiElement to: aTargetRiElement
]

{ #category : 'actions' }
RiMatchingRepositoryStub >> openInNativeBrowser [
	"I have no folder."

	
]

{ #category : 'processing' }
RiMatchingRepositoryStub >> processCommits [
	"I have no commit to read: the tests give me my results."

	
]

{ #category : 'processing' }
RiMatchingRepositoryStub >> processMarks [
	"I have no mark to read."

	
]

{ #category : 'processing' }
RiMatchingRepositoryStub >> refreshUncommittedElements [

	elementsOfNextRefresh ifNotNil: [ :newElements | elements := newElements ]
]

{ #category : 'dependencies' }
RiMatchingRepositoryStub >> release [
	"I hold no native resource."

	
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> results: aCollection [

	results := aCollection
]

{ #category : 'processing' }
RiMatchingRepositoryStub >> stopFollowingModifications [

	isFollowed := false
]

{ #category : 'testing' }
RiMatchingRepositoryStub >> supportsUncommittedChanges [

	^ supportsUncommittedChanges
]

{ #category : 'accessing' }
RiMatchingRepositoryStub >> supportsUncommittedChanges: aBoolean [

	supportsUncommittedChanges := aBoolean
]
