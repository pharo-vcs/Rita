"
I am the generic part of a git repository seen by Rita, and the entry point of a backend. I own the elements (commits and uncommitted working copies) and their marks, and I answer questions about the graph of commits.

The UI navigates the projects with me, my elements, their marks and my pull requests, and never sees an object of the backend. When the user selects a change, it asks me the diff to draw with #newDiffFrom:to:showing:, through RiElement>>#diffTo:showing:. This is the only link between the model of the navigation and the model of the diffs.

To add a backend, make a subclass of me that reads it, such as RiceRepository, with a subclass of RiCommit:
- class-side #registeredRepositories answers the repositories to list;
- the hooks of #process build the elements and the marks;
- #newDiffFrom:to: and #newDiffFrom:to:showing: read the code of both versions into two trees of definitions, and give them to RiDiff, which compares them;
- #canBrowseCode, #canCheckout, #supportsPullRequests and #supportsUncommittedChanges tell what else the backend can do. All are false by default, and the UI then hides or disables these actions.

## Variables

### Instance variables

- **elementMarks** (`OrderedCollection of RiMark`): the marks of the branches and tags, without those of the image and of the working directory.
- **elements** (`OrderedCollection of RiElement`): the commits and the uncommitted changes, newest first.
- **elementById** (`Dictionary of String to RiCommit`): my commits by their full id.
- **announcer** (`Announcer`): announces `RiRepositoryModified`, nil until it is first asked.
"
Class {
	#name : 'RiRepository',
	#superclass : 'Object',
	#instVars : [
		'elementMarks',
		'elements',
		'elementById',
		'announcer'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'accessing' }
RiRepository class >> availableRepositories [
	"Answer the repositories of all the backends loaded in the image, sorted by name."

	^ (self allSubclasses flatCollect: [ :backend | backend registeredRepositories ] as: OrderedCollection) sorted: [ :repository | repository name asLowercase ] ascending
]

{ #category : 'testing' }
RiRepository class >> isAbstract [

	^ self == RiRepository
]

{ #category : 'accessing' }
RiRepository class >> registeredRepositories [
	"Hook: answer the repositories my backend knows. None by default."

	^ #(  )
]

{ #category : 'processing' }
RiRepository >> addCommitElement: aRiCommit [
	"Add aRiCommit to my elements. Commits have to be added newest first."

	elements add: aRiCommit.
	elementById at: aRiCommit id put: aRiCommit
]

{ #category : 'accessing' }
RiRepository >> ancestorsOrSelfOf: aRiElement [
	"Answer an IdentitySet holding aRiElement and all its ancestors, visiting each element once."

	| result pending |
	result := IdentitySet new.
	pending := OrderedCollection with: aRiElement.
	[ pending isEmpty ] whileFalse: [
			| element |
			element := pending removeLast.
			(result includes: element) ifFalse: [
					result add: element.
					pending addAll: element ancestors ] ].
	^ result
]

{ #category : 'processing' }
RiRepository >> announceModified [

	self announcer announce: RiRepositoryModified new
]

{ #category : 'accessing' }
RiRepository >> announcer [

	^ announcer ifNil: [ announcer := Announcer new ]
]

{ #category : 'actions' }
RiRepository >> browseCode [
	"Open a code browser on my current code, the one of HEAD. Only sent when #canBrowseCode."

	^ self subclassResponsibility
]

{ #category : 'testing' }
RiRepository >> canBrowseCode [
	"Answer whether my backend can open a code browser on the code of a commit. One that can overrides me, #browseCode and RiCommit>>#browseCode."

	^ false
]

{ #category : 'testing' }
RiRepository >> canCheckout [
	"Answer whether my backend can load a commit or a branch in the image. One that can overrides me, #checkoutBranch: and RiCommit>>#checkout."

	^ false
]

{ #category : 'actions' }
RiRepository >> checkoutBranch: aRiBranchMark [
	"Load the local branch of aRiBranchMark in the image. Only sent when #canCheckout."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiRepository >> commitAtSha: hexString [
	^ self commits detect: [ :each | each id = hexString ]
]

{ #category : 'accessing' }
RiRepository >> commits [
	^ elements reject: #isUncommited
]

{ #category : 'searching' }
RiRepository >> commitsMatching: aRiCommitSearch [
	"Answer the commits that match aRiCommitSearch, newest first. Only the commits already known by the repository can be answered."

	^ self commits select: [ :each | aRiCommitSearch matches: each ]
]

{ #category : 'accessing' }
RiRepository >> description [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiRepository >> elementById [

	^ elementById
]

{ #category : 'accessing' }
RiRepository >> elementMarks [
	^ elementMarks
]

{ #category : 'accessing' }
RiRepository >> elements [
	^ elements
]

{ #category : 'accessing' }
RiRepository >> elementsFrom: aRiElement downTo: aBoundRiElementOrNil [
	"Answer my elements that are aRiElement or one of its ancestors, in my order (newest first).
	When aBoundRiElementOrNil is not nil, also exclude it and its ancestors, so I answer the range strictly above the bound, up to aRiElement included."

	| scopeElements |
	scopeElements := self ancestorsOrSelfOf: aRiElement.
	aBoundRiElementOrNil ifNotNil: [ :bound | scopeElements removeAll: (self ancestorsOrSelfOf: bound) ].
	^ self elements select: [ :element | scopeElements includes: element ]
]

{ #category : 'processing' }
RiRepository >> ensureProcessed [
	elements ifNil: [ self process ]
]

{ #category : 'actions' }
RiRepository >> fetch [

	^ self subclassResponsibility
]

{ #category : 'processing' }
RiRepository >> followModifications [
	"Hook: start to send #announceModified each time my uncommitted changes can be different. Sent when my page opens, only when #supportsUncommittedChanges. Nothing to do by default."

	
]

{ #category : 'accessing' }
RiRepository >> name [

	^ self subclassResponsibility
]

{ #category : 'diffing' }
RiRepository >> newDiffFrom: aSourceRiElement to: aTargetRiElement [
	"Answer a RiDiff between two of my elements"

	^ self subclassResponsibility
]

{ #category : 'diffing' }
RiRepository >> newDiffFrom: aSourceRiElement to: aTargetRiElement showing: aRiUnchangedEntitiesScope [
	"Answer a RiDiff between two of my elements, with the entities without changes aRiUnchangedEntitiesScope chooses."

	^ self subclassResponsibility
]

{ #category : 'actions' }
RiRepository >> openInNativeBrowser [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiRepository >> previousReleaseElementOf: aRiElement [
	"Answer the previous release of aRiElement: the newest of its ancestors that is the commit of one of my tags (a release), or nil if there is none."

	| tagTipElements ancestors |
	tagTipElements := IdentitySet withAll: (self elementMarks
			                   select: #isTagMark
			                   thenCollect: #element).
	ancestors := self ancestorsOrSelfOf: aRiElement.
	^ self elements
		  detect: [ :element | element ~~ aRiElement and: [ (ancestors includes: element) and: [ tagTipElements includes: element ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'printing' }
RiRepository >> printOn: aStream [
	"Append a sequence of characters to aStream that identify the receiver."

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self name;
		nextPut: $)
]

{ #category : 'processing' }
RiRepository >> process [
	"Build my elements and marks by walking the repository, starting from the children-most leaves: branches and tags.
	The backend specific steps are the hooks #processTips, #processCommits, #processMarks, #processImageMark and #processWorkdirMark."

	elementMarks := OrderedCollection new.
	elements := OrderedCollection new.
	elementById := Dictionary new.
	self processTips.
	self processCommits.
	self processCommitGraph.
	self processMarks.
	self processImageMark.
	self processWorkdirMark
]

{ #category : 'processing' }
RiRepository >> processCommitGraph [
	"Connect all collected RiCommits in terms of child/parent. The parents are looked up by id in a dictionary, so no commit is read again from the repository. This cache made the opening of Pharo (38k commits) go from 7.5sec to 4sec"

	self commits do: [ :each |
		each ancestorIds collect: [ :ancestorId | elementById at: ancestorId ] thenDo: [ :ancestor |
			ancestor addChildren: each.
			each addAncestor: ancestor ] ]
]

{ #category : 'processing' }
RiRepository >> processCommits [
	"Hook: create the commit elements, newest first, and add each of them with #addCommitElement:."

	^ self subclassResponsibility
]

{ #category : 'processing' }
RiRepository >> processImageMark [
	"Hook: add a mark for the commit the running image is based on. Nothing to do by default."

	
]

{ #category : 'processing' }
RiRepository >> processMarks [
	"Hook: add the marks of the branches and the tags to the commit elements, and to my element marks."

	^ self subclassResponsibility
]

{ #category : 'processing' }
RiRepository >> processTips [
	"Hook: determine the branches and tags the commits are walked from. Nothing to do by default."

	
]

{ #category : 'processing' }
RiRepository >> processWorkdirMark [
	"Hook: add a mark for the changes of the working directory. Nothing to do by default."

	
]

{ #category : 'accessing' }
RiRepository >> pullRequests [
	"Answer the pull requests of my repository that Rita can review. A backend without pull requests answers none."

	^ #(  )
]

{ #category : 'processing' }
RiRepository >> refresh [
	self reset; process
]

{ #category : 'processing' }
RiRepository >> refreshUncommittedElements [
	"Update my uncommitted elements and the marks of the image and of the working directory. This is much faster than #process, because the commits are not read again. Do nothing when I was never processed, or when my backend has no uncommitted changes."

	(elements isNil or: [ self supportsUncommittedChanges not ]) ifTrue: [ ^ self ].
	"A new collection, because the old one can be read in the background by the graph of the commits."
	elements := self commits.
	elements do: [ :element | element marks removeAllSuchThat: [ :mark | mark isCurrentVersionMark ] ].
	self processImageMark.
	self processWorkdirMark
]

{ #category : 'dependencies' }
RiRepository >> release [

	^ self subclassResponsibility
]

{ #category : 'processing' }
RiRepository >> reset [

	elementById := elementMarks := elements := nil
]

{ #category : 'accessing' }
RiRepository >> rootCommit [
	"Return the root commit of the project."

	^ self commits last
]

{ #category : 'processing' }
RiRepository >> stopFollowingModifications [
	"Hook: undo #followModifications. Sent when my page closes. Nothing to do by default."

	
]

{ #category : 'testing' }
RiRepository >> supportsPullRequests [
	"Answer whether #pullRequests can answer some. I must be fast: the UI asks me each time it is refreshed."

	^ false
]

{ #category : 'testing' }
RiRepository >> supportsUncommittedChanges [
	"Answer whether my backend can show changes that are not committed yet. One that can overrides me, the hooks #processImageMark and #processWorkdirMark, and #followModifications with #stopFollowingModifications when it can know that they changed."

	^ false
]
