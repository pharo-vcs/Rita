"
I am a RiCommit that reads an IceGitCommit of Iceberg.

## Variables

### Instance variables

- **iceGitCommit** (`IceGitCommit`): the commit of Iceberg I read.
"
Class {
	#name : 'RiceCommit',
	#superclass : 'RiCommit',
	#instVars : [
		'iceGitCommit'
	],
	#category : 'Rita-Iceberg-Repository',
	#package : 'Rita-Iceberg',
	#tag : 'Repository'
}

{ #category : 'instance creation' }
RiceCommit class >> repository: aRiRepository iceGitCommit: anIceCommit [
	^ self basicNew
		initializeWithRepository: aRiRepository iceGitCommit: anIceCommit;
		yourself
]

{ #category : 'accessing' }
RiceCommit >> ancestorIds [

	^ iceGitCommit ancestorIds
]

{ #category : 'accessing' }
RiceCommit >> author [

	^ self signatureFrom: iceGitCommit libgitCommit author
]

{ #category : 'accessing' }
RiceCommit >> authorName [
	^ iceGitCommit author
]

{ #category : 'actions' }
RiceCommit >> browseCode [

	RiceCommitBrowseUtility browse: iceGitCommit
]

{ #category : 'accessing' }
RiceCommit >> changedFilePaths [

	| libgitCommit paths diff |
	self ancestors ifEmpty: [ ^ #(  ) ].
	libgitCommit := iceGitCommit libgitCommit.
	paths := Set new.
	diff := libgitCommit tree diffTo: (libgitCommit parentAt: 1) tree options: LGitDiffOptions defaults.
	diff deltasDo: [ :delta |
		paths
			add: delta oldFile path;
			add: delta newFile path ].
	^ paths asArray
]

{ #category : 'actions' }
RiceCommit >> checkout [

	iceGitCommit checkout
]

{ #category : 'accessing' }
RiceCommit >> comment [
	^ iceGitCommit comment
]

{ #category : 'accessing' }
RiceCommit >> committer [

	^ self signatureFrom: iceGitCommit libgitCommit committer
]

{ #category : 'accessing' }
RiceCommit >> date [

	^ iceGitCommit datetime asDate
]

{ #category : 'accessing' }
RiceCommit >> iceGitCommit [
	^ iceGitCommit
]

{ #category : 'accessing' }
RiceCommit >> id [
	^ iceGitCommit id
]

{ #category : 'initialization' }
RiceCommit >> initializeWithRepository: aRiRepository iceGitCommit: anIceGitCommit [

	self initializeWithRepository: aRiRepository.
	iceGitCommit := anIceGitCommit
]

{ #category : 'accessing' }
RiceCommit >> shortId [
	^ iceGitCommit shortId
]

{ #category : 'private' }
RiceCommit >> signatureFrom: anLGitSignature [

	^ RiSignature name: anLGitSignature name email: anLGitSignature email dateAndTime: anLGitSignature dateAndTime
]
