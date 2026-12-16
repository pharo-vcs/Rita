"
I am a RiPullRequest that reads an IceGitHubPullRequest. I know the RiRepository and the GitHub remote I belong to: I fetch my head from GitHub, locate its merge base with the base commit, and answer the commits of that range and the cumulative diff between them.

## Variables

### Instance variables

- **iceGitHubPullRequest** (`IceGitHubPullRequest`): the pull request of Iceberg I read.
- **riRepository** (`RiceRepository`): the repository I belong to.
- **remote** (`IceGitRemote`): the GitHub remote I fetch my head from.
- **fetched** (`Boolean`): whether my head was fetched, so that it is fetched only once.
- **headCommit** (`IceGitCommit`): my last commit, nil until it is first asked, because reading it fetches my head.
- **mergeBaseCommit** (`IceGitCommit`): the commit my diff starts from, nil until it is first asked, because reading it fetches my head.
"
Class {
	#name : 'RicePullRequest',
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
RicePullRequest class >> from: anIceGitHubPullRequest repository: aRiRepository remote: anIceRemote [

	^ self new
		  iceGitHubPullRequest: anIceGitHubPullRequest;
		  riRepository: aRiRepository;
		  remote: anIceRemote;
		  yourself
]

{ #category : 'accessing' }
RicePullRequest >> author [

	^ self iceGitHubPullRequest author
]

{ #category : 'accessing' }
RicePullRequest >> baseLabel [

	^ self iceGitHubPullRequest baseLabel
]

{ #category : 'accessing' }
RicePullRequest >> baseSHA [

	^ self iceGitHubPullRequest baseSHA
]

{ #category : 'accessing' }
RicePullRequest >> commits [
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
	riCommitByIceCommit at: self mergeBaseCommit put: (RiceCommit repository: self riRepository iceGitCommit: self mergeBaseCommit).
	riCommits := OrderedCollection new.

	"First we create all ri commits, then close the walk even if one of them fails"
	[
		walk commitsDo: [ :iceCommit |
				| riCommit |
				riCommit := RiceCommit repository: self riRepository iceGitCommit: iceCommit.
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
RicePullRequest >> diff [

	^ (RiceDiffBuilder newVersion: self headCommit oldVersion: self mergeBaseCommit) build
]

{ #category : 'actions' }
RicePullRequest >> fetchHead [
	"Fetch my head into a local tracking ref so its objects are available for walking and diffing.
	I use GitHub's refs/pull/<N>/head on my remote, which is fork-safe."

	fetched ifTrue: [ ^ self ].
	self remote doFetchWithRefSpec: ('refs/pull/{1}/head:refs/remotes/{2}/pull/{1}/head' format: {
				 self number.
				 self remote name }).
	fetched := true
]

{ #category : 'accessing' }
RicePullRequest >> headCommit [

	^ headCommit ifNil: [
			  self fetchHead.
			  headCommit := self riRepository iceRepository revparse: self headSHA ]
]

{ #category : 'accessing' }
RicePullRequest >> headLabel [

	^ self iceGitHubPullRequest headLabel
]

{ #category : 'accessing' }
RicePullRequest >> headSHA [

	^ self iceGitHubPullRequest headSHA
]

{ #category : 'accessing' }
RicePullRequest >> htmlUrl [

	^ self iceGitHubPullRequest htmlUrl
]

{ #category : 'accessing' }
RicePullRequest >> iceGitHubPullRequest [

	^ iceGitHubPullRequest
]

{ #category : 'accessing' }
RicePullRequest >> iceGitHubPullRequest: anIceGitHubPullRequest [

	iceGitHubPullRequest := anIceGitHubPullRequest
]

{ #category : 'initialization' }
RicePullRequest >> initialize [

	super initialize.
	fetched := false
]

{ #category : 'accessing' }
RicePullRequest >> mergeBaseCommit [

	^ mergeBaseCommit ifNil: [
			  self fetchHead.
			  mergeBaseCommit := self riRepository iceRepository revparse: (self riRepository iceRepository mergeBaseBetween: self headSHA and: self baseSHA) ]
]

{ #category : 'accessing' }
RicePullRequest >> number [

	^ self iceGitHubPullRequest number
]

{ #category : 'accessing' }
RicePullRequest >> remote [

	^ remote
]

{ #category : 'accessing' }
RicePullRequest >> remote: anIceRemote [

	remote := anIceRemote
]

{ #category : 'accessing' }
RicePullRequest >> riRepository [

	^ riRepository
]

{ #category : 'accessing' }
RicePullRequest >> riRepository: aRiRepository [

	riRepository := aRiRepository
]

{ #category : 'accessing' }
RicePullRequest >> state [

	^ self iceGitHubPullRequest state
]

{ #category : 'accessing' }
RicePullRequest >> title [

	^ self iceGitHubPullRequest title
]
