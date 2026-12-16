Class {
	#name : 'RiceRepositoryModelTest',
	#superclass : 'RiceTestCase',
	#category : 'Rita-Iceberg-Tests-Repository',
	#package : 'Rita-Iceberg-Tests',
	#tag : 'Repository'
}

{ #category : 'tests' }
RiceRepositoryModelTest >> testAllAncestors [
	"
	input:

	4 		B
	|
	3
	|\
	| 2   A
	|/
	1

	"

	| c1 c2 c3 c4 e1 e2 e3 e4 |
	c1 := self commitWithMessage: '1'.
	c2 := self commitWithMessage: '2'.
	self createTag: 'A'.
	c3 := self commitWithMessage: '3' andParents: {
		      c2.
		      c1 }.
	c4 := self commitWithMessage: '4'.
	self createTag: 'B'.

	self buildRepository.

	e1 := repository elementByCommit at: c1.
	e2 := repository elementByCommit at: c2.
	e3 := repository elementByCommit at: c3.
	e4 := repository elementByCommit at: c4.

	self assertEmpty: e1 allAncestors.
	self assertCollection: e2 allAncestors hasSameElements: { e1 }.
	self assertCollection: e3 allAncestors hasSameElements: {
		e2.
		e1 }.
	self assertCollection: e4 allAncestors hasSameElements: {
		e3.
		e2.
		e1 }
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testAllChildren [
	"
	input:

	4 		B
	|
	3
	|\
	| 2   A
	|/
	1

	"

	| c1 c2 c3 c4 e1 e2 e3 e4 |
	c1 := self commitWithMessage: '1'.
	c2 := self commitWithMessage: '2'.
	self createTag: 'A'.
	c3 := self commitWithMessage: '3' andParents: {
		      c2.
		      c1 }.
	c4 := self commitWithMessage: '4'.
	self createTag: 'B'.

	self buildRepository.

	e1 := repository elementByCommit at: c1.
	e2 := repository elementByCommit at: c2.
	e3 := repository elementByCommit at: c3.
	e4 := repository elementByCommit at: c4.

	self assertCollection: e1 allChildren hasSameElements: {
		e3.
		e4.
		e2 }.
	self assertCollection: e2 allChildren hasSameElements: {
		e3.
		e4 }.
	self assertCollection: e3 allChildren hasSameElements: { e4 }.
	self assertEmpty: e4 allChildren
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testAnnouncesTheChangesOfAModifiedPackage [
	"Iceberg announces nothing for a package that is already dirty."

	| count |
	self commitWithMessage: '1'.
	self repository workingCopy basicAddPackage: ((IcePackage named: 'Rita-Iceberg-Tests' repository: self repository)
		 beDirty;
		 yourself).
	self buildRepository.
	count := 0.
	repository announcer when: RiRepositoryModified do: [ count := count + 1 ] for: self.

	repository codeChanged: (MethodAdded method: self class >> testSelector).
	self assert: count equals: 1.

	repository codeChanged: (MethodAdded method: Object >> #printString).
	self assert: count equals: 1
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testAnnouncesTheModificationsOfItsRepositoryOnlyWhileFollowed [

	| count |
	self commitWithMessage: '1'.
	self buildRepository.
	count := 0.
	repository announcer when: RiRepositoryModified do: [ count := count + 1 ] for: self.

	Iceberg announcer announce: (IceRepositoryModified for: self repository).
	self assert: count equals: 0.

	repository followModifications.
	Iceberg announcer announce: (IceRepositoryModified for: self repository).
	self assert: count equals: 1.
	Iceberg announcer announce: (IceRepositoryModified for: IceLibgitRepository new).
	self assert: count equals: 1.

	repository stopFollowingModifications.
	Iceberg announcer announce: (IceRepositoryModified for: self repository).
	self assert: count equals: 1
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testAuthorIsASignatureOfTheModel [

	| commit |
	self commitWithMessage: '1'.
	self buildRepository.
	commit := repository commits first.

	self assert: commit author class identicalTo: RiSignature.
	self assert: commit author name equals: commit authorName.
	self assert: commit author equals: commit author
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testBranchMarkOfALocalBranch [

	| mark |
	self commitWithMessage: '1'.
	self buildRepository.

	mark := repository elementMarks detect: [ :each | each isBranchMark ].

	self assert: mark isOnlyLocal.
	self assert: mark shortname equals: self repository branch shortname
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testCheckoutBranchChangesTheBranchOfTheRepository [

	| mark firstBranch |
	self commitWithMessage: '1'.
	firstBranch := self repository branch shortname.
	self checkoutBranch: 'other'.
	self buildRepository.
	mark := repository elementMarks detect: [ :each | each isBranchMark and: [ each shortname = firstBranch ] ].

	repository checkoutBranch: mark.

	self assert: self repository branch shortname equals: firstBranch
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testElementsFromDownTo [
	"
	input:

	4 		B
	|
	3
	|
	2 		A
	|
	1

	"

	| c1 c2 c3 c4 e1 e2 e3 e4 |
	c1 := self commitWithMessage: '1'.
	c2 := self commitWithMessage: '2'.
	self createTag: 'A'.
	c3 := self commitWithMessage: '3'.
	c4 := self commitWithMessage: '4'.
	self createTag: 'B'.

	self buildRepository.

	e1 := repository elementByCommit at: c1.
	e2 := repository elementByCommit at: c2.
	e3 := repository elementByCommit at: c3.
	e4 := repository elementByCommit at: c4.

	self assertCollection: (repository elementsFrom: e4 downTo: e2) hasSameElements: {
			e3.
			e4 }.
	self assertCollection: (repository elementsFrom: e4 downTo: nil) hasSameElements: {
			e1.
			e2.
			e3.
			e4 }.
	self assertCollection: (repository elementsFrom: e2 downTo: e1) hasSameElements: { e2 }
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testImageAndWorkdirChangesShareOneUncommittedElement [

	| file uncommitted |
	file := self repository location / 'file.txt'.
	file writeStreamDo: [ :stream | stream << 'before' ].
	self repository index addPath: (file relativeTo: self repository location).
	self repository workingCopy referenceCommit: (self repository commitIndexWithMessage: '1' andParents: #(  )).
	file ensureDelete.
	file writeStreamDo: [ :stream | stream << 'after, and longer' ].
	self repository workingCopy basicAddPackage: ((IcePackage named: 'Rita-Model' repository: self repository)
		 beDirty;
		 yourself).

	self buildRepository.

	uncommitted := repository elements select: [ :each | each isUncommited ].
	self assert: uncommitted size equals: 1.
	self assertCollection: (uncommitted first marks collect: [ :mark | mark class ]) hasSameElements: {
		RiImageMark.
		RiWorkdirMark }.
	self assert: repository elements first identicalTo: uncommitted first
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testMerge [
	"
	input:

	3 		B
	|\
	| 2
	|/
	1 		A

	"

	| c1 c2 c3 e1 e2 e3 |
	c1 := self commitWithMessage: '1'.
	self createTag: 'A'.
	c2 := self commitWithMessage: '2'.
	c3 := self commitWithMessage: '3' andParents: {
		      c2.
		      c1 }.
	self createTag: 'B'.

	self buildRepository.

	self assert: repository elements size equals: 3.
	self assert: repository elementMarks size equals: 3.

	e1 := repository elementByCommit at: c1.
	e2 := repository elementByCommit at: c2.
	e3 := repository elementByCommit at: c3.

	"ancestors"
	self assertEmpty: e1 ancestors.
	self assert: e2 ancestors equals: { e1 }.
	self assert: e3 ancestors equals: {
		e2.
		e1 }.

	"children"
	self assert: e1 children equals: {
		e3.
		e2 }.
	self assert: e2 children equals: { e3 }.
	self assertEmpty: e3 children
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testPreviousReleaseElement [
	"
	input:

	4 		B
	|
	3
	|
	2 		A
	|
	1

	"

	| c2 c4 e2 e4 |
	self commitWithMessage: '1'.
	c2 := self commitWithMessage: '2'.
	self createTag: 'A'.
	self commitWithMessage: '3'.
	c4 := self commitWithMessage: '4'.
	self createTag: 'B'.

	self buildRepository.

	e2 := repository elementByCommit at: c2.
	e4 := repository elementByCommit at: c4.

	self assert: (repository previousReleaseElementOf: e4) equals: e2.
	self assert: (repository previousReleaseElementOf: e2) isNil
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testPullRequestsNeedAGitHubRemote [

	self commitWithMessage: '1'.
	self buildRepository.

	self deny: repository supportsPullRequests
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testRefresh [

	repository := RiceRepository iceRepository: self repository.
	repository refresh.
	self assert: repository elements size equals: 0.
	self assert: repository elementMarks size equals: 0.

	self commitWithMessage: '1'.

	"It is not automatically refreshed:"
	self assert: repository elements size equals: 0.
	self assert: repository elementMarks size equals: 0.

	"Refresh:"
	repository refresh.
	self assert: repository elements size equals: 1.
	self assert: repository elementMarks size equals: 1. "master"

	"Same applies to tags, they need a refresh:"
	self createTag: 'A'.
	self assert: repository elementMarks size equals: 1.
	repository refresh.
	self assert: repository elementMarks size equals: 2. "master, b"

]

{ #category : 'tests' }
RiceRepositoryModelTest >> testRefreshUncommittedElementsFollowsTheWorkingDirectory [

	| file commit element uncommitted |
	file := self repository location / 'file.txt'.
	file writeStreamDo: [ :stream | stream << 'before' ].
	self repository index addPath: (file relativeTo: self repository location).
	commit := self repository commitIndexWithMessage: '1' andParents: #(  ).
	self repository workingCopy referenceCommit: commit.
	self buildRepository.
	element := repository elementByCommit at: commit.
	self assertCollection: repository elements hasSameElements: { element }.

	file ensureDelete.
	file writeStreamDo: [ :stream | stream << 'after, and longer' ].
	repository refreshUncommittedElements.

	self assert: repository elements size equals: 2.
	uncommitted := repository elements first.
	self assert: uncommitted isUncommited.
	self assert: (uncommitted marks collect: [ :mark | mark class ] as: Array) equals: { RiWorkdirMark }.
	"The commits are not read again."
	self assert: repository elements last identicalTo: element.
	element marks do: [ :mark | self deny: mark isCurrentVersionMark ].

	file ensureDelete.
	file writeStreamDo: [ :stream | stream << 'before' ].
	repository refreshUncommittedElements.

	self assertCollection: repository elements hasSameElements: { element }.
	self assert: (element marks count: [ :mark | mark isCurrentVersionMark ]) equals: 1
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testRefreshUncommittedElementsReadsTheNewCommits [

	| commit |
	self commitWithMessage: '1'.
	self buildRepository.
	commit := self commitWithMessage: '2'.

	repository refreshUncommittedElements.

	self assert: repository commits size equals: 2.
	self assert: repository commits first id equals: commit id
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testSimple [
	"
	input:

	3 		A
	|
	2
	|
	1

	"

	self commitWithMessage: '1'.
	self commitWithMessage: '2'.
	self commitWithMessage: '3'.
	self createTag: 'A'.
	
	self buildRepository.

	self assert: repository elements size equals: 3.
	self assert: repository elementMarks size equals: 2.

]

{ #category : 'tests' }
RiceRepositoryModelTest >> testUnknownReferenceCommit [
	"Opening a repository whose working copy reference commit is unknown (e.g. not present in the local clone yet) should not raise, and no IMAGE mark is added (while the WORKDIR mark is)."

	| unknownCommit |
	self commitWithMessage: '1'.
	self repository workingCopy basicAddPackage: (IcePackage named: 'Rita-Model' repository: self repository).
	unknownCommit := IceUnknownCommit new
		                 repository: self repository;
		                 id: 'deadbeefdeadbeefdeadbeefdeadbeefdeadbeef';
		                 yourself.
	self repository workingCopy referenceCommit: unknownCommit.

	self shouldnt: [ self buildRepository ] raise: KeyNotFound.

	self assert: (repository elements noneSatisfy: [ :each | each marks anySatisfy: [ :mark | mark isKindOf: RiImageMark ] ]).
	self assert: (repository elements anySatisfy: [ :each | each marks anySatisfy: [ :mark | mark isKindOf: RiWorkdirMark ] ])
]

{ #category : 'tests' }
RiceRepositoryModelTest >> testUnknownReferenceCommitWithModifiedFiles [
	"Iceberg cannot compare a working copy whose reference commit is unknown: the files modified on disk must not add an uncommitted element, whose diff would read every package and fail."

	| file commit |
	file := self repository location / 'file.txt'.
	file writeStreamDo: [ :stream | stream << 'before' ].
	self repository index addPath: (file relativeTo: self repository location).
	commit := self repository commitIndexWithMessage: '1' andParents: #(  ).
	file ensureDelete.
	file writeStreamDo: [ :stream | stream << 'after, and longer' ].

	self buildRepository.
	self assert: repository elements size equals: 2.

	self repository workingCopy referenceCommit: (IceUnknownCommit new
		 repository: self repository;
		 id: 'deadbeefdeadbeefdeadbeefdeadbeefdeadbeef';
		 yourself).
	self buildRepository.

	self assertCollection: repository elements hasSameElements: { (repository elementByCommit at: commit) }.
	self assert: (repository elements first marks anySatisfy: [ :mark | mark description = 'Workdir mark' ])
]
