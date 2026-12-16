"
I check how a `RiBranchMark` tells where its branch is: in the local clone, on a remote, or both.
"
Class {
	#name : 'RiMarkTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
RiMarkTest >> testBranchIsOnlyLocalUntilARemoteHasIt [

	| mark |
	mark := RiBranchMark shortname: 'main'.
	mark beLocal.
	self assert: mark isOnlyLocal.

	mark remoteName: 'origin'.

	self assert: mark isLocal.
	self deny: mark isOnlyLocal
]

{ #category : 'tests' }
RiMarkTest >> testBranchOfARemoteIsNotLocal [

	| mark |
	mark := RiBranchMark shortname: 'main'.
	mark remoteName: 'origin'.

	self deny: mark isLocal.
	self deny: mark isOnlyLocal
]
