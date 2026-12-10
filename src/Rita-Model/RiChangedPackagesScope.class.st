"
I show the untouched classes, traits and extensions of the touched packages, the default of `RiSettings`. A backend reads each touched package whole, but no other package.
"
Class {
	#name : 'RiChangedPackagesScope',
	#superclass : 'RiUnchangedEntitiesScope',
	#category : 'Rita-Model-Diff',
	#package : 'Rita-Model',
	#tag : 'Diff'
}

{ #category : 'accessing' }
RiChangedPackagesScope class >> label [

	^ 'Those of the touched packages'
]

{ #category : 'reading' }
RiChangedPackagesScope >> packagesToReadAmongTouched: touchedPackagesBlock all: allPackagesBlock [

	^ touchedPackagesBlock value
]

{ #category : 'testing' }
RiChangedPackagesScope >> showsUnchangedBehavior: aNode [
	"Show the unchanged classes of a package that has changes."

	^ aNode parent hasChanges
]
