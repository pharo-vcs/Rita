"
I am a RiRepository that reads an IceLibgitRepository of Iceberg. I build the commit elements by walking the revisions of libgit, and I add the marks of the branches and tags, of the image and of the working directory.
"
Class {
	#name : 'RiIcebergRepository',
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
RiIcebergRepository class >> iceRepository: anIceLibgitRepository [
	^ self basicNew
		initializeWithIceRepository: anIceLibgitRepository;
		yourself
]

{ #category : 'accessing' }
RiIcebergRepository class >> registeredRepositories [

	^ IceRepository registry collect: [ :iceRepository | self iceRepository: iceRepository ]
]

{ #category : 'actions' }
RiIcebergRepository >> browseCode [

	RiCommitBrowseUtility browse: iceRepository headCommit
]

{ #category : 'testing' }
RiIcebergRepository >> canBrowseCode [

	^ true
]

{ #category : 'testing' }
RiIcebergRepository >> canCheckout [

	^ true
]

{ #category : 'actions' }
RiIcebergRepository >> checkoutBranch: aRiBranchMark [

	(iceRepository branchNamed: aRiBranchMark shortname) checkout
]

{ #category : 'private' }
RiIcebergRepository >> codeChanged: aSystemAnnouncement [

	(aSystemAnnouncement packagesAffected anySatisfy: [ :package | package isNotNil and: [ iceRepository includesPackageNamed: package name ] ]) ifTrue: [ self announceModified ]
]

{ #category : 'accessing' }
RiIcebergRepository >> description [
	^ iceRepository description
]

{ #category : 'accessing' }
RiIcebergRepository >> elementByCommit [

	^ elementByCommit
]

{ #category : 'actions' }
RiIcebergRepository >> fetch [
	iceRepository fetch
]

{ #category : 'processing' }
RiIcebergRepository >> followModifications [
	"Iceberg announces a package only when it becomes dirty. The next changes of the same package come only from the announcements of the system."

	Iceberg announcer weak when: IceRepositoryModified send: #iceRepositoryModified: to: self.
	self class codeChangeAnnouncer weak when: ClassAnnouncement , MethodAnnouncement , PackageTagAnnouncement send: #codeChanged: to: self
]

{ #category : 'private' }
RiIcebergRepository >> gitHubRemotes [

	^ iceRepository remotes select: [ :remote | remote host = 'github.com' ]
]

{ #category : 'diffing' }
RiIcebergRepository >> iceObjectFor: aRiElement [
	"Answer the Iceberg object that stands for aRiElement: its commit, or the working copy when it is not committed"

	^ aRiElement isUncommited ifTrue: [ iceRepository workingCopy ] ifFalse: [ aRiElement iceGitCommit ]
]

{ #category : 'accessing' }
RiIcebergRepository >> iceRepository [
	^ iceRepository
]

{ #category : 'private' }
RiIcebergRepository >> iceRepositoryModified: anIceRepositoryModified [

	anIceRepositoryModified repository == iceRepository ifTrue: [ self announceModified ]
]

{ #category : 'accessing' }
RiIcebergRepository >> initializeWithIceRepository: anIceLibgitRepository [

	self initialize.
	iceRepository := anIceLibgitRepository
]

{ #category : 'accessing' }
RiIcebergRepository >> name [
	^ iceRepository name
]

{ #category : 'diffing' }
RiIcebergRepository >> newDiffFrom: aSourceRiElement to: aTargetRiElement [

	^ (RiIcebergDiffBuilder newVersion: (self iceObjectFor: aSourceRiElement) oldVersion: (self iceObjectFor: aTargetRiElement)) build
]

{ #category : 'diffing' }
RiIcebergRepository >> newDiffFrom: aSourceRiElement to: aTargetRiElement showing: aRiUnchangedEntitiesScope [

	^ (RiIcebergDiffBuilder newVersion: (self iceObjectFor: aSourceRiElement) oldVersion: (self iceObjectFor: aTargetRiElement)) buildShowing: aRiUnchangedEntitiesScope
]

{ #category : 'private' }
RiIcebergRepository >> newIceCommitWalk [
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
RiIcebergRepository >> openInNativeBrowser [
	iceRepository location openInNativeBrowser
]

{ #category : 'private' }
RiIcebergRepository >> processBranchMark: anIceBranch [
	"A local branch and a remote branch of the same name on the same commit share one mark."

	| element mark |
	element := elementByCommit at: anIceBranch commit.

	mark := element marks detect: [ :each | each isBranchMark and: [ each shortname = anIceBranch shortname ] ] ifNone: [ element addMark: (RiBranchMark shortname: anIceBranch shortname) ].

	anIceBranch isLocal ifTrue: [ mark beLocal ] ifFalse: [ mark remoteName: anIceBranch remoteName ].

	elementMarks add: mark
]

{ #category : 'processing' }
RiIcebergRepository >> processCommits [
	"Determine the commits in the proper order via Libgit's revwalk."

	elementByCommit := Dictionary new.
	iceRepository head isUnbornBranch ifTrue: [ ^ self ].

	self withIceCommitWalkDo: [ :walk |
		walk commitsDo: [ :each |
			| newCommit |
			newCommit := RiIcebergCommit repository: self iceGitCommit: each.
			self addCommitElement: newCommit.
			elementByCommit at: each put: newCommit ] ]
]

{ #category : 'processing' }
RiIcebergRepository >> processImageMark [
	"Add an IMAGE mark to the commit my working copy is based on, or to the uncommitted element when it is modified.
	When the reference commit is unknown (e.g. it is not present in the local clone), there is nothing to mark."

	| element |
	iceRepository hasLoadedPackages ifFalse: [ ^ self ].

	element := elementByCommit at: iceRepository workingCopy referenceCommit ifAbsent: [ ^ self ].

	iceRepository workingCopy isModified ifTrue: [ element := self uncommittedElementOn: element ].

	element addMark: RiImageMark new
]

{ #category : 'processing' }
RiIcebergRepository >> processMarks [

	iceBranches do: [ :each | self processBranchMark: each ].
	iceTags do: [ :each | self processTagMark: each ]
]

{ #category : 'private' }
RiIcebergRepository >> processTagMark: anIceTag [

	| mark |
	mark := (elementByCommit at: anIceTag commit) addMark: (RiTagMark name: anIceTag name).
	elementMarks add: mark
]

{ #category : 'processing' }
RiIcebergRepository >> processTips [
	"Note: /HEAD branches were problematic, and they seem to be unwanted"

	iceBranches := iceRepository allBranches reject: [ :each | each isUnbornBranch or: [ each name endsWith: '/HEAD' ] ].
	iceTags := iceRepository tags
]

{ #category : 'processing' }
RiIcebergRepository >> processWorkdirMark [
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
RiIcebergRepository >> pullRequests [
	"Answer the GitHub pull requests of the remotes of my Iceberg repository. This asks GitHub, so it is slow."

	| api |
	api := IceGitHubAPI new.
	^ self gitHubRemotes flatCollect: [ :remote |
		  (api getPullRequests: remote owner project: remote projectName) all collect: [ :json | RiIcebergPullRequest from: (IceGitHubPullRequest fromJSON: json) repository: self remote: remote ] ]
]

{ #category : 'processing' }
RiIcebergRepository >> refreshUncommittedElements [
	"The commits are read again when HEAD is not one I know, for example after a commit."

	elements ifNil: [ ^ self ].
	(iceRepository headCommit isNoCommit or: [ elementByCommit includesKey: iceRepository headCommit ]) ifTrue: [ super refreshUncommittedElements ] ifFalse: [ self process ]
]

{ #category : 'dependencies' }
RiIcebergRepository >> release [

	iceRepository free
]

{ #category : 'processing' }
RiIcebergRepository >> reset [

	super reset.
	elementByCommit := iceBranches := iceTags := nil
]

{ #category : 'processing' }
RiIcebergRepository >> stopFollowingModifications [

	Iceberg announcer unsubscribe: self.
	self class codeChangeAnnouncer unsubscribe: self
]

{ #category : 'testing' }
RiIcebergRepository >> supportsPullRequests [
	"Pull requests are read from GitHub, so one of my remotes must be there."

	^ self gitHubRemotes isNotEmpty
]

{ #category : 'testing' }
RiIcebergRepository >> supportsUncommittedChanges [

	^ true
]

{ #category : 'private' }
RiIcebergRepository >> uncommittedElementOn: aRiCommit [
	"Answer the element of the uncommitted changes based on aRiCommit, added just before it when there is none yet. The changes of the image and those of the working directory share it, because its diff is the one of the working copy of Iceberg in both cases."

	^ elements detect: [ :element | element isUncommited and: [ element referenceCommit == aRiCommit ] ] ifNone: [
		  elements
			  add: (RiUncommitedWorkingCopy new
				   referenceCommit: aRiCommit;
				   yourself)
			  before: aRiCommit ]
]

{ #category : 'private' }
RiIcebergRepository >> withIceCommitWalkDo: aBlock [
	"Evaluate aBlock with a new IceCommitWalk, then close the walk even if the block fails, so its libgit2 revwalk is freed without waiting for the garbage collector."

	| walk |
	walk := self newIceCommitWalk.
	^ [ aBlock value: walk ] ensure: [ walk close ]
]
