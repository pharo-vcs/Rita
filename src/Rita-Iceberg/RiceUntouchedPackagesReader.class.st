"
I answer the Iceberg changes a `RiceDiffBuilder` imports to show untouched elements, those without changes, next to its changes. A `RiUnchangedEntitiesScope` tells me which packages to read whole: none, the touched ones or all of them. I replace the changed files of these packages by one change of their directory, which `RiceGitChangeImporter` reads whole.

I find the package directory of a change by visiting it, as `RiceChangeImporter` does: only a change of a git file is in a package directory.

Use me through `RiceDiffBuilder>>#buildShowing:`.

Instance variables:
- builder: the `RiceDiffBuilder` whose versions I read, and that knows which directories are packages.
- visitedPackagePath: the package directory of the change I visit, nil when it is in none.
"
Class {
	#name : 'RiceUntouchedPackagesReader',
	#superclass : 'Object',
	#instVars : [
		'visitedPackagePath',
		'builder'
	],
	#category : 'Rita-Iceberg-Changes',
	#package : 'Rita-Iceberg',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiceUntouchedPackagesReader class >> builder: anIcebergDiffBuilder [

	^ self new
		  builder: anIcebergDiffBuilder;
		  yourself
]

{ #category : 'reading' }
RiceUntouchedPackagesReader >> allPackagePaths [
	"Answer the paths of the package directories of both versions I read."

	| codePath |
	codePath := self codePath.
	^ (builder versions flatCollect: [ :version |
		   | codeDirectory |
		   codeDirectory := version fileSystem resolve: codePath.
		   codeDirectory exists ifTrue: [ codeDirectory directories select: [ :each | builder isValidPackage: each ] thenCollect: [ :each | codePath / each basename ] ] ifFalse: [ #(  ) ] ]) asSet
]

{ #category : 'accessing' }
RiceUntouchedPackagesReader >> builder: anIcebergDiffBuilder [

	builder := anIcebergDiffBuilder
]

{ #category : 'reading' }
RiceUntouchedPackagesReader >> changesShowing: aRiUnchangedEntitiesScope from: changes [
	"Answer changes, in which the changed files of the packages aRiUnchangedEntitiesScope reads whole are replaced by one change of their directory."

	| packagePaths |
	packagePaths := (aRiUnchangedEntitiesScope packagesToReadAmongTouched: [ self touchedPackagePathsIn: changes ] all: [ self allPackagePaths ]) asSet.
	packagePaths ifEmpty: [ ^ changes ].
	^ (changes reject: [ :change | packagePaths includes: (self packagePathOf: change) ]) , (packagePaths asArray collect: [ :each | IceGitChange on: each pathString ])
]

{ #category : 'private' }
RiceUntouchedPackagesReader >> codePath [
	"Answer the relative path of the directory of the packages, empty when they are at the root of the repository."

	^ RelativePath withAll: (builder repository subdirectory substrings: '/')
]

{ #category : 'private' }
RiceUntouchedPackagesReader >> packagePathOf: aChange [
	"Answer the path of the package directory aChange is in, or nil when it is in none."

	visitedPackagePath := nil.
	aChange accept: self.
	^ visitedPackagePath
]

{ #category : 'private' }
RiceUntouchedPackagesReader >> packagePathOfFileAt: aPath [
	"Answer the path of the package directory of the file at aPath, or nil when it is in none."

	| directoryPath |
	directoryPath := aPath parent.
	(directoryPath isEmpty or: [ directoryPath parent ~= self codePath ]) ifTrue: [ ^ nil ].
	^ (builder versions anySatisfy: [ :version |
		   | directory |
		   directory := version fileSystem resolve: directoryPath.
		   directory exists and: [ builder isValidPackage: directory ] ]) ifTrue: [ directoryPath ] ifFalse: [ nil ]
]

{ #category : 'reading' }
RiceUntouchedPackagesReader >> touchedPackagePathsIn: changes [
	"Answer the paths of the package directories that have a changed file."

	^ (changes collect: [ :change | self packagePathOf: change ] thenSelect: [ :each | each isNotNil ]) asSet
]

{ #category : 'visiting' }
RiceUntouchedPackagesReader >> visitCypressPropertiesChange: anIceCypressPropertiesChange [
	"The properties of the repository are in no package directory."

	
]

{ #category : 'visiting' }
RiceUntouchedPackagesReader >> visitGitChange: anIceGitChange [

	visitedPackagePath := self packagePathOfFileAt: anIceGitChange path
]

{ #category : 'visiting' }
RiceUntouchedPackagesReader >> visitImageChange: anIceImageChange [
	"A package of the image is no package directory."

	
]

{ #category : 'visiting' }
RiceUntouchedPackagesReader >> visitMemoryChange: anIceMemoryChange [
	"A package in memory is no package directory."

	
]

{ #category : 'visiting' }
RiceUntouchedPackagesReader >> visitProjectChange: anIceProjectChange [
	"The project file is in no package directory."

	
]
