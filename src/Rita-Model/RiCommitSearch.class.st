"
I am a search of commits made of several filters. All filters are empty by default, and a commit matches when it matches every filled filter. When all my filters are empty I match no commit, to avoid answering the whole history by mistake.

`RiRepository>>#commitsMatching:` selects the commits I match. `RiRepositorySearchPresenter>>#search` builds me from the dialog of the search.

## Filters

A filter matches when its trimmed text is contained in the searched text, ignoring the case.

- `fileName`: the path of a file changed by the commit.
- `packageName`, `className`, `methodSelector`: a package, a class (or a trait, or the class extended by an extension) or a method changed by the commit.
- `commitId`, `message`: the id and the message of the commit.
- `author`: the name or the email of the author of the commit.

## Design Rationale

- A method filter alone matches the methods with this name in every class. With a class or a package filter, the method must belong to this class or package, and the class to the package.
- The root commit has no parent to compare with, so it never matches a file, package, class or method filter.

## Implementation Notes

`matches:` checks the cheap text filters first, then the changed files, then the changed code. The last two compare the commit with its parent and are slow, so a commit rejected by a cheaper filter never reaches them.

## Variables

### Instance variables

- **fileName** (`String`): the filter on the paths of the changed files.
- **packageName** (`String`): the filter on the changed packages.
- **className** (`String`): the filter on the changed classes and traits.
- **methodSelector** (`String`): the filter on the changed methods.
- **commitId** (`String`): the filter on the id of the commit.
- **message** (`String`): the filter on the message of the commit.
- **author** (`String`): the filter on the name and the email of the author.
"
Class {
	#name : 'RiCommitSearch',
	#superclass : 'Object',
	#traits : 'TIsEmpty',
	#classTraits : 'TIsEmpty classTrait',
	#instVars : [
		'fileName',
		'packageName',
		'className',
		'methodSelector',
		'commitId',
		'message',
		'author'
	],
	#category : 'Rita-Model-Search',
	#package : 'Rita-Model',
	#tag : 'Search'
}

{ #category : 'accessing' }
RiCommitSearch >> author [

	^ author
]

{ #category : 'accessing' }
RiCommitSearch >> author: aString [

	author := aString
]

{ #category : 'accessing' }
RiCommitSearch >> className [

	^ className
]

{ #category : 'accessing' }
RiCommitSearch >> className: aString [

	className := aString
]

{ #category : 'accessing' }
RiCommitSearch >> commitId [

	^ commitId
]

{ #category : 'accessing' }
RiCommitSearch >> commitId: aString [

	commitId := aString
]

{ #category : 'accessing' }
RiCommitSearch >> fileName [

	^ fileName
]

{ #category : 'accessing' }
RiCommitSearch >> fileName: aString [

	fileName := aString
]

{ #category : 'private' }
RiCommitSearch >> hasCodeFilter [

	^ {
		  packageName.
		  className.
		  methodSelector } anySatisfy: [ :each | each trimBoth isNotEmpty ]
]

{ #category : 'initialization' }
RiCommitSearch >> initialize [

	super initialize.
	fileName := ''.
	packageName := ''.
	className := ''.
	methodSelector := ''.
	commitId := ''.
	message := ''.
	author := ''
]

{ #category : 'testing' }
RiCommitSearch >> isEmpty [
	"Answer whether no filter is filled. Such a search would match every commit."

	^ {
		  fileName.
		  packageName.
		  className.
		  methodSelector.
		  commitId.
		  message.
		  author } allSatisfy: [ :each | each trimBoth isEmpty ]
]

{ #category : 'private' }
RiCommitSearch >> isMethodContainer: aDefinition [

	^ aDefinition isClassDefinition or: [ aDefinition isTraitDefinition or: [ aDefinition isExtensionDefinition ] ]
]

{ #category : 'testing' }
RiCommitSearch >> matches: aRiCommit [
	"Answer whether aRiCommit matches all the filled filters. The cheapest filters come first, because the others need to compare the commit with its parent."

	^ self isEmpty not and: [ (self matchesText: aRiCommit) and: [ (self matchesChangedFiles: aRiCommit) and: [ self matchesChangedCode: aRiCommit ] ] ]
]

{ #category : 'private' }
RiCommitSearch >> matchesChangedCode: aRiCommit [

	self hasCodeFilter ifFalse: [ ^ true ].
	aRiCommit ancestors ifEmpty: [ ^ false ].
	^ aRiCommit diffToParent tree allChildren anySatisfy: [ :node | self matchesCodeNode: node ]
]

{ #category : 'private' }
RiCommitSearch >> matchesChangedFiles: aRiCommit [

	fileName trimBoth ifEmpty: [ ^ true ].
	^ aRiCommit changedFilePaths anySatisfy: [ :path | self text: path contains: fileName ]
]

{ #category : 'private' }
RiCommitSearch >> matchesCodeNode: aNode [
	"The deepest filled level among the method, the class and the package says which nodes can match. The filters of the levels above apply to the owners of the node."

	| definition |
	aNode hasChanges ifFalse: [ ^ false ].
	definition := aNode definition.
	methodSelector trimBoth ifNotEmpty: [ ^ definition isMethodDefinition and: [ (self text: definition name contains: methodSelector) and: [ self matchesOwnersOfMethodNode: aNode ] ] ].
	className trimBoth ifNotEmpty: [ ^ (self isMethodContainer: definition) and: [ (self text: definition name contains: className) and: [ self matchesPackageOf: aNode ] ] ].
	^ definition isPackageDefinition and: [ self text: definition name contains: packageName ]
]

{ #category : 'private' }
RiCommitSearch >> matchesOwnersOfMethodNode: aMethodNode [

	className trimBoth ifNotEmpty: [
		| container |
		container := aMethodNode allParentNodes detect: [ :parentNode | self isMethodContainer: parentNode definition ] ifNone: [ ^ false ].
		(self text: container definition name contains: className) ifFalse: [ ^ false ] ].
	^ self matchesPackageOf: aMethodNode
]

{ #category : 'private' }
RiCommitSearch >> matchesPackageOf: aNode [

	packageName trimBoth ifEmpty: [ ^ true ].
	^ aNode allParentNodes anySatisfy: [ :parentNode | parentNode definition isPackageDefinition and: [ self text: parentNode definition name contains: packageName ] ]
]

{ #category : 'private' }
RiCommitSearch >> matchesText: aRiCommit [

	^ (self text: aRiCommit id contains: commitId) and: [
		  (self text: aRiCommit comment contains: message) and: [ (self text: aRiCommit authorName contains: author) or: [ self text: aRiCommit authorEmail contains: author ] ] ]
]

{ #category : 'accessing' }
RiCommitSearch >> message [

	^ message
]

{ #category : 'accessing' }
RiCommitSearch >> message: aString [

	message := aString
]

{ #category : 'accessing' }
RiCommitSearch >> methodSelector [

	^ methodSelector
]

{ #category : 'accessing' }
RiCommitSearch >> methodSelector: aString [

	methodSelector := aString
]

{ #category : 'accessing' }
RiCommitSearch >> packageName [

	^ packageName
]

{ #category : 'accessing' }
RiCommitSearch >> packageName: aString [

	packageName := aString
]

{ #category : 'private' }
RiCommitSearch >> text: aString contains: aFilter [
	"Answer whether aString contains aFilter once trimmed, ignoring the case. An empty filter is contained by any text."

	| trimmedFilter |
	trimmedFilter := aFilter trimBoth.
	trimmedFilter ifEmpty: [ ^ true ].
	^ aString includesSubstring: trimmedFilter caseSensitive: false
]
