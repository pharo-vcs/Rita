"
I am the generic part of a pull request: what the UI needs to list it and to show its commits. A subclass reads a concrete backend, such as `RicePullRequest`, and `RiRepository>>#pullRequests` answers its instances.

My commits are elements like those of the repository: once one is selected, its diff is asked to the repository.
"
Class {
	#name : 'RiPullRequest',
	#superclass : 'Object',
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'testing' }
RiPullRequest class >> isAbstract [

	^ self == RiPullRequest
]

{ #category : 'accessing' }
RiPullRequest >> commits [
	"Answer the RiCommits of my range, newest first. The ancestors and the children are those inside the range, and the commit my range starts from is an ancestor of the oldest one."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiPullRequest >> label [

	^ '#{1} {2}' format: {
		  self number.
		  self title }
]

{ #category : 'accessing' }
RiPullRequest >> number [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
RiPullRequest >> title [

	^ self subclassResponsibility
]
