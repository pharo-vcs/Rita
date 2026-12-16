"
I am a RiRepository that reads an IceLibgitRepository of Iceberg. I build the commit elements by walking the revisions of libgit, and I add the marks of the branches and tags, of the image and of the working directory.

## Variables

### Instance variables

- **iceRepository** (`IceLibgitRepository`): the repository of Iceberg I read.
- **iceBranches** (`Collection of IceBranch`): the branches to walk the commits from and to mark, without those named HEAD.
- **iceTags** (`Collection of IceTag`): the tags to walk the commits from and to mark.
- **elementByCommit** (`Dictionary of IceGitCommit to RiceCommit`): my elements by the commit they read, to link the commits and place the marks.
"
Class {
	#name : 'RiceRepository',
	#superclass : 'RiRepository',
	#instVars : [
		'iceRepository',
		'iceBranches',
		'iceTags',
		'elementByCommit'
	],
	#category : 'Rita-Iceberg-Repository',
	#package : 'Rita-Iceberg',
	#tag : 'Repository'
}

{ #category : 'instance creation' }
RiceRepository class >> iceRepository: anIceLibgitRepository [
	^ self basicNew
		initializeWithIceRepository: anIceLibgitRepository;
		yourself
]

{ #category : 'accessing' }
RiceRepository class >> registeredRepositories [

	^ IceRepository registry collect: [ :iceRepository | self iceRepository: iceRepository ]
]

{ #category : 'actions' }
RiceRepository >> browseCode [

	RiceCommitBrowseUtility browse: iceRepository headCommit
]

{ #category : 'testing' }
RiceRepository >> canBrowseCode [

	^ true
]

{ #category : 'testing' }
RiceRepository >> canCheckout [

	^ true
]

{ #category : 'actions' }
RiceRepository >> checkoutBranch: aRiBranchMark [

	(iceRepository branchNamed: aRiBranchMark shortname) checkout
]

{ #category : 'private' }
RiceRepository >> codeChanged: aSystemAnnouncement [

	(aSystemAnnouncement packagesAffected anySatisfy: [ :package | package isNotNil and: [ iceRepository includesPackageNamed: package name ] ]) ifTrue: [ self announceModified ]
]

{ #category : 'accessing' }
RiceRepository >> description [
	^ iceRepository description
]

{ #category : 'accessing' }
RiceRepository >> elementByCommit [

	^ elementByCommit
]

{ #category : 'actions' }
RiceRepository >> fetch [
	iceRepository fetch
]

{ #category : 'processing' }
RiceRepository >> followModifications [
	"Iceberg announces a package only when it becomes dirty. The next changes of the same package come only from the announcements of the system."

	Iceberg announcer weak when: IceRepositoryModified send: #iceRepositoryModified: to: self.
	self class codeChangeAnnouncer weak when: ClassAnnouncement , MethodAnnouncement , PackageTagAnnouncement send: #codeChanged: to: self
]

{ #category : 'private' }
RiceRepository >> gitHubRemotes [

	^ iceRepository remotes select: [ :remote | remote host = 'github.com' ]
]

{ #category : 'diffing' }
RiceRepository >> iceObjectFor: aRiElement [
	"Answer the Iceberg object that stands for aRiElement: its commit, or the working copy when it is not committed"

	^ aRiElement isUncommited ifTrue: [ iceRepository workingCopy ] ifFalse: [ aRiElement iceGitCommit ]
]

{ #category : 'accessing' }
RiceRepository >> iceRepository [
	^ iceRepository
]

{ #category : 'private' }
RiceRepository >> iceRepositoryModified: anIceRepositoryModified [

	anIceRepositoryModified repository == iceRepository ifTrue: [ self announceModified ]
]

{ #category : 'accessing' }
RiceRepository >> initializeWithIceRepository: anIceLibgitRepository [

	self initialize.
	iceRepository := anIceLibgitRepository
]

{ #category : 'accessing' }
RiceRepository >> name [
	^ iceRepository name
]

{ #category : 'diffing' }
RiceRepository >> newDiffFrom: aSourceRiElement to: aTargetRiElement [

	^ (RiceDiffBuilder newVersion: (self iceObjectFor: aSourceRiElement) oldVersion: (self iceObjectFor: aTargetRiElement)) build
]

{ #category : 'diffing' }
RiceRepository >> newDiffFrom: aSourceRiElement to: aTargetRiElement showing: aRiUnchangedEntitiesScope [

	^ (RiceDiffBuilder newVersion: (self iceObjectFor: aSourceRiElement) oldVersion: (self iceObjectFor: aTargetRiElement)) buildShowing: aRiUnchangedEntitiesScope
]

{ #category : 'private' }
RiceRepository >> newIceCommitWalk [
	"Answer a IceLibgitCommitWalk. Requires that #processTips was executed before."

	| walk |
	walk := iceRepository newCommitWalk.
	walk revwalk
		beSortedByCommitTime;
		beSortedParentsBeforeChildren.

	iceBranches do: [ :each | walk fromBranch: each ].
	iceTags do: [ :each | walk fromTag: each ].

	^ walk
]

{ #category : 'actions' }
RiceRepository >> openInNativeBrowser [
	iceRepository location openInNativeBrowser
]

{ #category : 'private' }
RiceRepository >> processBranchMark: anIceBranch [
	"A local branch and a remote branch of the same name on the same commit share one mark."

	| element mark |
	element := elementByCommit at: anIceBranch commit.

	mark := element marks detect: [ :each | each isBranchMark and: [ each shortname = anIceBranch shortname ] ] ifNone: [ element addMark: (RiBranchMark shortname: anIceBranch shortname) ].

	anIceBranch isLocal ifTrue: [ mark beLocal ] ifFalse: [ mark remoteName: anIceBranch remoteName ].

	elementMarks add: mark
]

{ #category : 'processing' }
RiceRepository >> processCommits [
	"Determine the commits in the proper order via Libgit's revwalk."

	elementByCommit := Dictionary new.
	iceRepository head isUnbornBranch ifTrue: [ ^ self ].

	self withIceCommitWalkDo: [ :walk |
		walk commitsDo: [ :each |
			| newCommit |
			newCommit := RiceCommit repository: self iceGitCommit: each.
			self addCommitElement: newCommit.
			elementByCommit at: each put: newCommit ] ]
]

{ #category : 'processing' }
RiceRepository >> processImageMark [
	"Add an IMAGE mark to the commit my working copy is based on, or to the uncommitted element when it is modified.
	When the reference commit is unknown (e.g. it is not present in the local clone), there is nothing to mark."

	| element |
	iceRepository hasLoadedPackages ifFalse: [ ^ self ].

	element := elementByCommit at: iceRepository workingCopy referenceCommit ifAbsent: [ ^ self ].

	iceRepository workingCopy isModified ifTrue: [ element := self uncommittedElementOn: element ].

	element addMark: RiImageMark new
]

{ #category : 'processing' }
RiceRepository >> processMarks [

	iceBranches do: [ :each | self processBranchMark: each ].
	iceTags do: [ :each | self processTagMark: each ]
]

{ #category : 'private' }
RiceRepository >> processTagMark: anIceTag [

	| mark |
	mark := (elementByCommit at: anIceTag commit) addMark: (RiTagMark name: anIceTag name).
	elementMarks add: mark
]

{ #category : 'processing' }
RiceRepository >> processTips [
	"Note: /HEAD branches were problematic, and they seem to be unwanted"

	iceBranches := iceRepository allBranches reject: [ :each | each isUnbornBranch or: [ each name endsWith: '/HEAD' ] ].
	iceTags := iceRepository tags
]

{ #category : 'processing' }
RiceRepository >> processWorkdirMark [
	"Add a WORKDIR mark to the commit of my HEAD, or to the uncommitted element when there are changes in the working directory.
	When the HEAD commit is unknown (e.g. it is not present in the local clone), there is nothing to mark.
	When the reference commit of the working copy is unknown, the mark stays on the HEAD commit even with changes in the working directory: Iceberg cannot compare such a working copy. It sees every package of the repository as removed, which takes minutes to read in a large repository, then fails on the changed files."

	| element diff |
	iceRepository headCommit isNoCommit ifTrue: [ ^ self ].

	element := elementByCommit at: iceRepository headCommit ifAbsent: [ ^ self ].

	diff := (LGitDiff of: iceRepository repositoryHandle)
		        diffIndexToWorkDir;
		        yourself.

	(diff numberOfDeltas > 0 and: [ iceRepository workingCopy referenceCommit isUnknownCommit not ]) ifTrue: [ element := self uncommittedElementOn: element ].

	element addMark: RiWorkdirMark new
]

{ #category : 'accessing' }
RiceRepository >> pullRequests [
	"Answer the GitHub pull requests of the remotes of my Iceberg repository. This asks GitHub, so it is slow."

	| api |
	api := IceGitHubAPI new.
	^ self gitHubRemotes flatCollect: [ :remote |
		  (api getPullRequests: remote owner project: remote projectName) all collect: [ :json | RicePullRequest from: (IceGitHubPullRequest fromJSON: json) repository: self remote: remote ] ]
]

{ #category : 'processing' }
RiceRepository >> refreshUncommittedElements [
	"The commits are read again when HEAD is not one I know, for example after a commit."

	elements ifNil: [ ^ self ].
	(iceRepository headCommit isNoCommit or: [ elementByCommit includesKey: iceRepository headCommit ]) ifTrue: [ super refreshUncommittedElements ] ifFalse: [ self process ]
]

{ #category : 'dependencies' }
RiceRepository >> release [

	iceRepository free
]

{ #category : 'processing' }
RiceRepository >> reset [

	super reset.
	elementByCommit := iceBranches := iceTags := nil
]

{ #category : 'processing' }
RiceRepository >> stopFollowingModifications [

	Iceberg announcer unsubscribe: self.
	self class codeChangeAnnouncer unsubscribe: self
]

{ #category : 'testing' }
RiceRepository >> supportsPullRequests [
	"Pull requests are read from GitHub, so one of my remotes must be there."

	^ self gitHubRemotes isNotEmpty
]

{ #category : 'testing' }
RiceRepository >> supportsUncommittedChanges [

	^ true
]

{ #category : 'private' }
RiceRepository >> uncommittedElementOn: aRiCommit [
	"Answer the element of the uncommitted changes based on aRiCommit, added just before it when there is none yet. The changes of the image and those of the working directory share it, because its diff is the one of the working copy of Iceberg in both cases."

	^ elements detect: [ :element | element isUncommited and: [ element referenceCommit == aRiCommit ] ] ifNone: [
		  elements
			  add: (RiUncommitedWorkingCopy new
				   referenceCommit: aRiCommit;
				   yourself)
			  before: aRiCommit ]
]

{ #category : 'private' }
RiceRepository >> withIceCommitWalkDo: aBlock [
	"Evaluate aBlock with a new IceCommitWalk, then close the walk even if the block fails, so its libgit2 revwalk is freed without waiting for the garbage collector."

	| walk |
	walk := self newIceCommitWalk.
	^ [ aBlock value: walk ] ensure: [ walk close ]
]
