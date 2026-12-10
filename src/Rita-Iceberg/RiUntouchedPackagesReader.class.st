"
I answer the Iceberg changes a `RiceDiff` imports to show untouched elements, those without changes, next to its changes. A `RiUnchangedEntitiesScope` tells me which packages to read whole: none, the touched ones or all of them. I replace the changed files of these packages by one change of their directory, which `RiceGitChangeImporter` reads whole.

I find the package directory of a change by visiting it, as `RiceChangeImporter` does: only a change of a git file is in a package directory.

Use me through `RiceDiff>>#buildShowingUnchanged:`.

Instance variables:
- diff: the `RiceDiff` whose versions I read, and that knows which directories are packages.
- visitedPackagePath: the package directory of the change I visit, nil when it is in none.
"
Class {
	#name : 'RiUntouchedPackagesReader',
	#superclass : 'Object',
	#instVars : [
		'diff',
		'visitedPackagePath'
	],
	#category : 'Rita-Iceberg-Changes',
	#package : 'Rita-Iceberg',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
RiUntouchedPackagesReader class >> diff: aRiceDiff [

	^ self new
		  diff: aRiceDiff;
		  yourself
]

{ #category : 'reading' }
RiUntouchedPackagesReader >> allPackagePaths [
	"Answer the paths of the package directories of both versions of my diff."

	| codePath |
	codePath := self codePath.
	^ (self versions flatCollect: [ :version |
		   | codeDirectory |
		   codeDirectory := version fileSystem resolve: codePath.
		   codeDirectory exists ifTrue: [ codeDirectory directories select: [ :each | diff isValidPackage: each ] thenCollect: [ :each | codePath / each basename ] ] ifFalse: [ #(  ) ] ]) asSet
]

{ #category : 'reading' }
RiUntouchedPackagesReader >> changesShowing: aRiUnchangedEntitiesScope from: changes [
	"Answer changes, in which the changed files of the packages aRiUnchangedEntitiesScope reads whole are replaced by one change of their directory."

	| packagePaths |
	packagePaths := (aRiUnchangedEntitiesScope packagesToReadAmongTouched: [ self touchedPackagePathsIn: changes ] all: [ self allPackagePaths ]) asSet.
	packagePaths ifEmpty: [ ^ changes ].
	^ (changes reject: [ :change | packagePaths includes: (self packagePathOf: change) ]) , (packagePaths asArray collect: [ :each | IceGitChange on: each pathString ])
]

{ #category : 'private' }
RiUntouchedPackagesReader >> codePath [
	"Answer the relative path of the directory of the packages, empty when they are at the root of the repository."

	^ RelativePath withAll: (diff repository subdirectory substrings: '/')
]

{ #category : 'accessing' }
RiUntouchedPackagesReader >> diff: aRiceDiff [

	diff := aRiceDiff
]

{ #category : 'private' }
RiUntouchedPackagesReader >> packagePathOf: aChange [
	"Answer the path of the package directory aChange is in, or nil when it is in none."

	visitedPackagePath := nil.
	aChange accept: self.
	^ visitedPackagePath
]

{ #category : 'private' }
RiUntouchedPackagesReader >> packagePathOfFileAt: aPath [
	"Answer the path of the package directory of the file at aPath, or nil when it is in none."

	| directoryPath |
	directoryPath := aPath parent.
	(directoryPath isEmpty or: [ directoryPath parent ~= self codePath ]) ifTrue: [ ^ nil ].
	^ (self versions anySatisfy: [ :version |
		   | directory |
		   directory := version fileSystem resolve: directoryPath.
		   directory exists and: [ diff isValidPackage: directory ] ]) ifTrue: [ directoryPath ] ifFalse: [ nil ]
]

{ #category : 'reading' }
RiUntouchedPackagesReader >> touchedPackagePathsIn: changes [
	"Answer the paths of the package directories that have a changed file."

	^ (changes collect: [ :change | self packagePathOf: change ] thenSelect: [ :each | each isNotNil ]) asSet
]

{ #category : 'private' }
RiUntouchedPackagesReader >> versions [

	^ {
		  diff sourceVersion.
		  diff targetVersion }
]

{ #category : 'visiting' }
RiUntouchedPackagesReader >> visitCypressPropertiesChange: anIceCypressPropertiesChange [
	"The properties of the repository are in no package directory."

	
]

{ #category : 'visiting' }
RiUntouchedPackagesReader >> visitGitChange: anIceGitChange [

	visitedPackagePath := self packagePathOfFileAt: anIceGitChange path
]

{ #category : 'visiting' }
RiUntouchedPackagesReader >> visitImageChange: anIceImageChange [
	"A package of the image is no package directory."

	
]

{ #category : 'visiting' }
RiUntouchedPackagesReader >> visitMemoryChange: anIceMemoryChange [
	"A package in memory is no package directory."

	
]

{ #category : 'visiting' }
RiUntouchedPackagesReader >> visitProjectChange: anIceProjectChange [
	"The project file is in no package directory."

	
]
