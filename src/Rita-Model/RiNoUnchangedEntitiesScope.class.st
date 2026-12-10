"
I show no untouched package, class, trait or extension: only the changes and their parents. A touched class may still show its untouched methods and properties, when my kinds include them.
"
Class {
	#name : 'RiNoUnchangedEntitiesScope',
	#superclass : 'RiUnchangedEntitiesScope',
	#category : 'Rita-Model-Diff',
	#package : 'Rita-Model',
	#tag : 'Diff'
}

{ #category : 'accessing' }
RiNoUnchangedEntitiesScope class >> label [

	^ 'None'
]

{ #category : 'reading' }
RiNoUnchangedEntitiesScope >> packagesToReadAmongTouched: touchedPackagesBlock all: allPackagesBlock [

	^ #(  )
]

{ #category : 'testing' }
RiNoUnchangedEntitiesScope >> showsUnchangedBehavior: aNode [

	^ false
]
