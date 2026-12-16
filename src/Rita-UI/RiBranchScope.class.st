"
I am the scope that restricts the displayed commits to a branch, represented by a RiBranchMark.

## Variables

### Instance variables

- **branchMark** (`RiBranchMark`): the mark of the branch to show.
"
Class {
	#name : 'RiBranchScope',
	#superclass : 'RiScope',
	#instVars : [
		'branchMark'
	],
	#category : 'Rita-UI-Models',
	#package : 'Rita-UI',
	#tag : 'Models'
}

{ #category : 'instance creation' }
RiBranchScope class >> branchMark: aRiBranchMark [

	^ self new branchMark: aRiBranchMark
]

{ #category : 'accessing' }
RiBranchScope >> branchMark [

	^ branchMark
]

{ #category : 'accessing' }
RiBranchScope >> branchMark: aRiBranchMark [

	branchMark := aRiBranchMark
]

{ #category : 'accessing' }
RiBranchScope >> iconName [

	^ #branch
]

{ #category : 'accessing' }
RiBranchScope >> label [

	^ branchMark isOnlyLocal ifTrue: [ branchMark shortname ] ifFalse: [ branchMark remoteName , '/' , branchMark shortname ]
]

{ #category : 'accessing' }
RiBranchScope >> mark [

	^ branchMark
]
