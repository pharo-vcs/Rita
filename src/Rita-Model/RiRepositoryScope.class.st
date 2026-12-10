"
I show every class, trait and extension of the repository, and every package, even empty, when my kinds include #packages. The untouched packages start folded. A backend reads every package of both versions, which is slow on large repositories.
"
Class {
	#name : 'RiRepositoryScope',
	#superclass : 'RiUnchangedEntitiesScope',
	#category : 'Rita-Model-Diff',
	#package : 'Rita-Model',
	#tag : 'Diff'
}

{ #category : 'accessing' }
RiRepositoryScope class >> label [

	^ 'Those of the whole repository'
]

{ #category : 'testing' }
RiRepositoryScope >> foldsUnchangedPackages [

	^ true
]

{ #category : 'reading' }
RiRepositoryScope >> packagesToReadAmongTouched: touchedPackagesBlock all: allPackagesBlock [

	^ allPackagesBlock value
]

{ #category : 'testing' }
RiRepositoryScope >> showsEmptyUntouchedPackages [

	^ true
]

{ #category : 'testing' }
RiRepositoryScope >> showsUnchangedBehavior: aNode [

	^ true
]
