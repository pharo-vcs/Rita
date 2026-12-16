"
I open a browser on the code of a commit without loading it in the image: I import the packages of the commit in a Ring environment and browse that environment.

I have only class-side methods, used by the context menus of the list of repositories and of the list of commits. I read all the packages of the commit, which takes time on a large repository.
"
Class {
	#name : 'RiceCommitBrowseUtility',
	#superclass : 'Object',
	#category : 'Rita-Iceberg-Support',
	#package : 'Rita-Iceberg',
	#tag : 'Support'
}

{ #category : 'opening' }
RiceCommitBrowseUtility class >> browse: iceCommit [
	(self ringEnvironmentFor: iceCommit) browse
]

{ #category : 'opening' }
RiceCommitBrowseUtility class >> ringEnvironmentFor: iceCommit [
	| aRGEnvironment |
	aRGEnvironment := RGEnvironment new.
	iceCommit packages do: [ :package | 
		(IceSavedPackageVersion fromCommit: iceCommit package: package)
			mcSnapshot importInto: aRGEnvironment asPackageNamed: package name ].
	^ aRGEnvironment
		clean;
		yourself
]
