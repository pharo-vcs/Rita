"
I am a RiCommit that reads an IceGitCommit of Iceberg.
"
Class {
	#name : 'RiIcebergCommit',
	#superclass : 'RiCommit',
	#instVars : [
		'iceGitCommit'
	],
	#category : 'Rita-Iceberg-Repository',
	#package : 'Rita-Iceberg',
	#tag : 'Repository'
}

{ #category : 'instance creation' }
RiIcebergCommit class >> repository: aRiRepository iceGitCommit: anIceCommit [
	^ self basicNew
		initializeWithRepository: aRiRepository iceGitCommit: anIceCommit;
		yourself
]

{ #category : 'accessing' }
RiIcebergCommit >> ancestorIds [

	^ iceGitCommit ancestorIds
]

{ #category : 'accessing' }
RiIcebergCommit >> author [

	^ self signatureFrom: iceGitCommit libgitCommit author
]

{ #category : 'accessing' }
RiIcebergCommit >> authorName [
	^ iceGitCommit author
]

{ #category : 'actions' }
RiIcebergCommit >> browseCode [

	RiCommitBrowseUtility browse: iceGitCommit
]

{ #category : 'accessing' }
RiIcebergCommit >> changedFilePaths [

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
RiIcebergCommit >> checkout [

	iceGitCommit checkout
]

{ #category : 'accessing' }
RiIcebergCommit >> comment [
	^ iceGitCommit comment
]

{ #category : 'accessing' }
RiIcebergCommit >> committer [

	^ self signatureFrom: iceGitCommit libgitCommit committer
]

{ #category : 'accessing' }
RiIcebergCommit >> date [

	^ iceGitCommit datetime asDate
]

{ #category : 'accessing' }
RiIcebergCommit >> iceGitCommit [
	^ iceGitCommit
]

{ #category : 'accessing' }
RiIcebergCommit >> id [
	^ iceGitCommit id
]

{ #category : 'initialization' }
RiIcebergCommit >> initializeWithRepository: aRiRepository iceGitCommit: anIceGitCommit [

	self initializeWithRepository: aRiRepository.
	iceGitCommit := anIceGitCommit
]

{ #category : 'accessing' }
RiIcebergCommit >> shortId [
	^ iceGitCommit shortId
]

{ #category : 'private' }
RiIcebergCommit >> signatureFrom: anLGitSignature [

	^ RiSignature name: anLGitSignature name email: anLGitSignature email dateAndTime: anLGitSignature dateAndTime
]
