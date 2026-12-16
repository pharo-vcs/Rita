"
I am a RiPullRequest that reads an IceGitHubPullRequest. I know the RiRepository and the GitHub remote I belong to: I fetch my head from GitHub, locate its merge base with the base commit, and answer the commits of that range and the cumulative diff between them.
"
Class {
	#name : 'RiIcebergPullRequest',
	#superclass : 'RiPullRequest',
	#instVars : [
		'iceGitHubPullRequest',
		'riRepository',
		'remote',
		'fetched',
		'headCommit',
		'mergeBaseCommit'
	],
	#category : 'Rita-Iceberg-Models',
	#package : 'Rita-Iceberg',
	#tag : 'Models'
}

{ #category : 'instance creation' }
RiIcebergPullRequest class >> from: anIceGitHubPullRequest repository: aRiRepository remote: anIceRemote [

	^ self new
		  iceGitHubPullRequest: anIceGitHubPullRequest;
		  riRepository: aRiRepository;
		  remote: anIceRemote;
		  yourself
]

{ #category : 'accessing' }
RiIcebergPullRequest >> author [

	^ self iceGitHubPullRequest author
]

{ #category : 'accessing' }
RiIcebergPullRequest >> baseLabel [

	^ self iceGitHubPullRequest baseLabel
]

{ #category : 'accessing' }
RiIcebergPullRequest >> baseSHA [

	^ self iceGitHubPullRequest baseSHA
]

{ #category : 'accessing' }
RiIcebergPullRequest >> commits [
	"Answer the RiCommits of my range (merge base excluded), newest first, with ancestors and children wired among them, and the merge base wired as the boundary ancestor of the oldest commit."

	| walk riCommits riCommitByIceCommit |
	self fetchHead.

	walk := self riRepository iceRepository newCommitWalk.
	walk revwalk
		beSortedByCommitTime;
		beSortedParentsBeforeChildren.

	walk fromCommit: self headCommit.
	walk uptoCommit: self mergeBaseCommit.

	riCommitByIceCommit := Dictionary new.
	riCommitByIceCommit at: self mergeBaseCommit put: (RiIcebergCommit repository: self riRepository iceGitCommit: self mergeBaseCommit).
	riCommits := OrderedCollection new.

	"First we create all ri commits, then close the walk even if one of them fails"
	[
		walk commitsDo: [ :iceCommit |
				| riCommit |
				riCommit := RiIcebergCommit repository: self riRepository iceGitCommit: iceCommit.
				riCommitByIceCommit at: iceCommit put: riCommit.
				riCommits add: riCommit ] ] ensure: [ walk close ].

	"Then we associate the ancestors"
	riCommits do: [ :riCommit |
			riCommit iceGitCommit ancestors do: [ :iceAncestor |
					riCommitByIceCommit at: iceAncestor ifPresent: [ :ancestorRiCommit |
							riCommit addAncestor: ancestorRiCommit.
							ancestorRiCommit addChildren: riCommit ] ] ].

	^ riCommits
]

{ #category : 'accessing' }
RiIcebergPullRequest >> diff [

	^ (RiIcebergDiffBuilder newVersion: self headCommit oldVersion: self mergeBaseCommit) build
]

{ #category : 'actions' }
RiIcebergPullRequest >> fetchHead [
	"Fetch my head into a local tracking ref so its objects are available for walking and diffing.
	I use GitHub's refs/pull/<N>/head on my remote, which is fork-safe."

	fetched ifTrue: [ ^ self ].
	self remote doFetchWithRefSpec: ('refs/pull/{1}/head:refs/remotes/{2}/pull/{1}/head' format: {
				 self number.
				 self remote name }).
	fetched := true
]

{ #category : 'accessing' }
RiIcebergPullRequest >> headCommit [

	^ headCommit ifNil: [
			  self fetchHead.
			  headCommit := self riRepository iceRepository revparse: self headSHA ]
]

{ #category : 'accessing' }
RiIcebergPullRequest >> headLabel [

	^ self iceGitHubPullRequest headLabel
]

{ #category : 'accessing' }
RiIcebergPullRequest >> headSHA [

	^ self iceGitHubPullRequest headSHA
]

{ #category : 'accessing' }
RiIcebergPullRequest >> htmlUrl [

	^ self iceGitHubPullRequest htmlUrl
]

{ #category : 'accessing' }
RiIcebergPullRequest >> iceGitHubPullRequest [

	^ iceGitHubPullRequest
]

{ #category : 'accessing' }
RiIcebergPullRequest >> iceGitHubPullRequest: anIceGitHubPullRequest [

	iceGitHubPullRequest := anIceGitHubPullRequest
]

{ #category : 'initialization' }
RiIcebergPullRequest >> initialize [

	super initialize.
	fetched := false
]

{ #category : 'accessing' }
RiIcebergPullRequest >> mergeBaseCommit [

	^ mergeBaseCommit ifNil: [
			  self fetchHead.
			  mergeBaseCommit := self riRepository iceRepository revparse: (self riRepository iceRepository mergeBaseBetween: self headSHA and: self baseSHA) ]
]

{ #category : 'accessing' }
RiIcebergPullRequest >> number [

	^ self iceGitHubPullRequest number
]

{ #category : 'accessing' }
RiIcebergPullRequest >> remote [

	^ remote
]

{ #category : 'accessing' }
RiIcebergPullRequest >> remote: anIceRemote [

	remote := anIceRemote
]

{ #category : 'accessing' }
RiIcebergPullRequest >> riRepository [

	^ riRepository
]

{ #category : 'accessing' }
RiIcebergPullRequest >> riRepository: aRiRepository [

	riRepository := aRiRepository
]

{ #category : 'accessing' }
RiIcebergPullRequest >> state [

	^ self iceGitHubPullRequest state
]

{ #category : 'accessing' }
RiIcebergPullRequest >> title [

	^ self iceGitHubPullRequest title
]
