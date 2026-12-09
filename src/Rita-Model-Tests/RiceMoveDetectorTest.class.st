"
I test `RiceMoveDetector` without git: each test builds by hand the definition trees of the old and the new version, merges them as `RiceDiff` does, then runs the detector on the merged tree.

Instance variables:
- oldTree: the definitions of the old version.
- newTree: the definitions of the new version.
- tree: the merged tree of operations, once the detector ran on it.
"
Class {
	#name : 'RiceMoveDetectorTest',
	#superclass : 'TestCase',
	#instVars : [
		'oldTree',
		'newTree',
		'tree'
	],
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'building' }
RiceMoveDetectorTest >> classIn: aTree package: packageName named: className [

	^ (aTree childAt: packageName ifAbsentPut: [ RicePackageDefinition named: packageName ]) childAt: className ifAbsentPut: [ RiceClassDefinition named: className ]
]

{ #category : 'running' }
RiceMoveDetectorTest >> detect [

	self detectWithMinimumSimilarity: RiceMoveDetector defaultMinimumSimilarityPercentage / 100
]

{ #category : 'running' }
RiceMoveDetectorTest >> detectWithMinimumSimilarity: aFraction [

	| diff |
	diff := RiceDiff new.
	tree := diff mergedTreeOf: newTree with: oldTree.
	(RiceMoveDetector diff: diff)
		minimumSimilarity: aFraction;
		detectIn: tree
]

{ #category : 'building' }
RiceMoveDetectorTest >> fileIn: aTree directory: directoryName named: fileName contents: aString [

	^ (aTree childAt: directoryName ifAbsentPut: [ RiceDirectoryDefinition named: directoryName path: (RelativePath withAll: { directoryName }) ]) addChild: (RiceFileDefinition
		   named: fileName
		   path: (RelativePath withAll: {
			    directoryName.
			    fileName })
		   contents: aString utf8Encoded)
]

{ #category : 'building' }
RiceMoveDetectorTest >> methodIn: aTree package: packageName class: className source: aString [

	| selector |
	selector := (RBParser parseMethod: aString) selector.
	^ (self classIn: aTree package: packageName named: className) addChild: (RiceMethodDefinition
		   className: className
		   classIsMeta: false
		   protocol: 'accessing'
		   name: selector
		   sourceCode: aString)
]

{ #category : 'accessing' }
RiceMoveDetectorTest >> methodKey: aSelector [

	^ 'Method (inst): ' , aSelector
]

{ #category : 'accessing' }
RiceMoveDetectorTest >> nodeAt: aCollection [

	^ aCollection inject: tree into: [ :node :key | node / key ]
]

{ #category : 'building' }
RiceMoveDetectorTest >> renameClassSharingTwoMethodsOfThree [
	"Foo becomes Bar, which keeps two of its methods and adds one: they have 2 of 3 methods in common."

	#( 'a ^ 1' 'b ^ 2' ) do: [ :source |
		self
			methodIn: oldTree
			package: 'PackageA'
			class: 'Foo'
			source: source ].
	#( 'a ^ 1' 'b ^ 2' 'c ^ 3' ) do: [ :source |
		self
			methodIn: newTree
			package: 'PackageA'
			class: 'Bar'
			source: source ]
]

{ #category : 'running' }
RiceMoveDetectorTest >> setUp [

	super setUp.
	oldTree := RiceNode value: RiceRootDefinition new.
	newTree := RiceNode value: RiceRootDefinition new
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testClassMovedToAnotherPackage [

	| move origin |
	self
		methodIn: oldTree
		package: 'PackageA'
		class: 'Foo'
		source: 'bar ^ 1'.
	self
		methodIn: newTree
		package: 'PackageB'
		class: 'Foo'
		source: 'bar ^ 1'.

	self detect.

	move := (self nodeAt: #( 'PackageB' 'Foo' )) value.
	origin := (self nodeAt: #( 'PackageA' 'Foo' )) value.
	self assert: move isMove.
	self deny: move isRename.
	self assert: move originContainerName equals: 'PackageA'.
	self assert: origin isMoveOrigin.
	self assert: origin destination identicalTo: move.
	self assert: move origin identicalTo: origin.
	self assert: origin destinationContainerName equals: 'PackageB'.
	self assertEmpty: (self nodeAt: #( 'PackageA' 'Foo' )) children.
	self assert: (self nodeAt: {
		 'PackageB'.
		 'Foo'.
		 (self methodKey: #bar) }) value isNoModification
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testClassRenamed [

	#( 'a ^ 1' 'b ^ 2' 'c ^ 3' ) do: [ :source |
		self
			methodIn: oldTree
			package: 'PackageA'
			class: 'Foo'
			source: source ].
	#( 'a ^ 1' 'b ^ 2' 'c ^ 3' 'd ^ 4' ) do: [ :source |
		self
			methodIn: newTree
			package: 'PackageA'
			class: 'Bar'
			source: source ].

	self detect.

	self assert: (self nodeAt: #( 'PackageA' 'Bar' )) value isRename.
	self deny: ((self nodeAt: #( 'PackageA' )) includesKey: 'Foo').
	self assert: (self nodeAt: {
		 'PackageA'.
		 'Bar'.
		 (self methodKey: #d) }) value isAddition
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testClassRenamedInAnotherPackageKeepsItsFormerPlace [

	| rename |
	#( 'a ^ 1' 'b ^ 2' 'c ^ 3' ) do: [ :source |
		self
			methodIn: oldTree
			package: 'PackageA'
			class: 'Foo'
			source: source ].
	#( 'a ^ 1' 'b ^ 2' 'c ^ 3' ) do: [ :source |
		self
			methodIn: newTree
			package: 'PackageB'
			class: 'Bar'
			source: source ].

	self detect.

	rename := (self nodeAt: #( 'PackageB' 'Bar' )) value.
	self assert: rename isRename.
	self assert: rename origin identicalTo: (self nodeAt: #( 'PackageA' 'Foo' )) value.
	self assert: rename origin isMoveOrigin
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testClassesAboveTheMinimumSimilarityArePaired [

	self renameClassSharingTwoMethodsOfThree.

	self detectWithMinimumSimilarity: 6 / 10.

	self assert: (self nodeAt: #( 'PackageA' 'Bar' )) value isRename.
	self deny: ((self nodeAt: #( 'PackageA' )) includesKey: 'Foo')
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testClassesBelowTheMinimumSimilarityAreNotPaired [

	self renameClassSharingTwoMethodsOfThree.

	self detectWithMinimumSimilarity: 7 / 10.

	self assert: (self nodeAt: #( 'PackageA' 'Bar' )) value isAddition.
	self assert: (self nodeAt: #( 'PackageA' 'Foo' )) value isRemoval
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testClassesWithFewMethodsInCommonAreNotPaired [

	#( 'a ^ 1' 'b ^ 2' ) do: [ :source |
		self
			methodIn: oldTree
			package: 'PackageA'
			class: 'Foo'
			source: source ].
	#( 'a ^ 1' 'c ^ 3' 'd ^ 4' ) do: [ :source |
		self
			methodIn: newTree
			package: 'PackageA'
			class: 'Bar'
			source: source ].

	self detect.

	self assert: (self nodeAt: #( 'PackageA' 'Bar' )) value isAddition.
	self assert: (self nodeAt: #( 'PackageA' 'Foo' )) value isRemoval
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testFileMoved [

	self
		fileIn: oldTree
		directory: 'docs'
		named: 'README.md'
		contents: 'Hello'.
	self
		fileIn: newTree
		directory: 'doc'
		named: 'README.md'
		contents: 'Hello world'.

	self detect.

	self assert: (self nodeAt: #( 'doc' 'README.md' )) value isMove.
	self assert: (self nodeAt: #( 'docs' 'README.md' )) value isMoveOrigin
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testFileRenamed [

	self
		fileIn: oldTree
		directory: 'doc'
		named: 'readme.txt'
		contents: 'Hello'.
	self
		fileIn: newTree
		directory: 'doc'
		named: 'README.md'
		contents: 'Hello'.

	self detect.

	self assert: (self nodeAt: #( 'doc' 'README.md' )) value isRename.
	self deny: ((self nodeAt: #( 'doc' )) includesKey: 'readme.txt')
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testMethodMovedToAnotherClass [

	| move |
	self
		methodIn: oldTree
		package: 'PackageA'
		class: 'Foo'
		source: 'bar ^ self baz + 1'.
	self classIn: oldTree package: 'PackageA' named: 'Other'.
	self classIn: newTree package: 'PackageA' named: 'Foo'.
	self
		methodIn: newTree
		package: 'PackageA'
		class: 'Other'
		source: 'bar ^ self baz + 1'.

	self detect.

	move := (self nodeAt: {
		         'PackageA'.
		         'Other'.
		         (self methodKey: #bar) }) value.
	self assert: move isMove.
	self deny: move isRename.
	self assert: move originContainerName equals: 'Foo'.
	self assert: (self nodeAt: {
		 'PackageA'.
		 'Foo'.
		 (self methodKey: #bar) }) value isMoveOrigin
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testMethodRenamed [

	| rename |
	self
		methodIn: oldTree
		package: 'PackageA'
		class: 'Foo'
		source: 'bar: anObject ^ self baz: anObject + 1'.
	self
		methodIn: newTree
		package: 'PackageA'
		class: 'Foo'
		source: 'qux: anObject ^ self baz: anObject + 1'.

	self detect.

	rename := (self nodeAt: {
		           'PackageA'.
		           'Foo'.
		           (self methodKey: #qux:) }) value.
	self assert: rename isRename.
	self assert: rename origin isNil.
	self assert: rename moveDescription equals: 'renamed from bar:'.
	self deny: ((self nodeAt: #( 'PackageA' 'Foo' )) includesKey: (self methodKey: #bar:))
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testMethodRenamedInAnotherClassKeepsItsFormerPlace [

	| rename |
	self
		methodIn: oldTree
		package: 'PackageA'
		class: 'Foo'
		source: 'bar: anObject ^ self baz: anObject + 1'.
	self classIn: oldTree package: 'PackageA' named: 'Other'.
	self classIn: newTree package: 'PackageA' named: 'Foo'.
	self
		methodIn: newTree
		package: 'PackageA'
		class: 'Other'
		source: 'qux: anObject ^ self baz: anObject + 1'.

	self detect.

	rename := (self nodeAt: {
		           'PackageA'.
		           'Other'.
		           (self methodKey: #qux:) }) value.
	self assert: rename isRename.
	self assert: rename moveDescription equals: 'renamed from bar: in Foo'.
	self assert: (self nodeAt: {
		 'PackageA'.
		 'Foo'.
		 (self methodKey: #bar:) }) value isMoveOrigin
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testMethodsWithTheSameBodyAreNotPaired [

	self
		methodIn: oldTree
		package: 'PackageA'
		class: 'Foo'
		source: 'bar ^ self baz'.
	self
		methodIn: oldTree
		package: 'PackageA'
		class: 'Foo'
		source: 'qux ^ self baz'.
	self
		methodIn: newTree
		package: 'PackageA'
		class: 'Foo'
		source: 'quux ^ self baz'.

	self detect.

	self assert: (self nodeAt: {
		 'PackageA'.
		 'Foo'.
		 (self methodKey: #quux) }) value isAddition.
	self assert: (self nodeAt: {
		 'PackageA'.
		 'Foo'.
		 (self methodKey: #bar) }) value isRemoval.
	self assert: (self nodeAt: {
		 'PackageA'.
		 'Foo'.
		 (self methodKey: #qux) }) value isRemoval
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testMinimumSimilarityComesFromTheSetting [

	| previous |
	previous := RiceMoveDetector minimumSimilarityPercentage.
	[
		RiceMoveDetector minimumSimilarityPercentage: 40.
		self assert: (RiceMoveDetector diff: RiceDiff new) minimumSimilarity equals: 2 / 5 ] ensure: [ RiceMoveDetector minimumSimilarityPercentage: previous ]
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testMovedClassComparesItsOldAndNewContents [

	self
		methodIn: oldTree
		package: 'PackageA'
		class: 'Foo'
		source: 'bar ^ 1'.
	self
		methodIn: oldTree
		package: 'PackageA'
		class: 'Foo'
		source: 'removed ^ 2'.
	self
		methodIn: newTree
		package: 'PackageB'
		class: 'Foo'
		source: 'bar ^ 3'.

	self detect.

	self assert: (self nodeAt: {
		 'PackageB'.
		 'Foo'.
		 (self methodKey: #bar) }) value isModification.
	self assert: (self nodeAt: {
		 'PackageB'.
		 'Foo'.
		 (self methodKey: #removed) }) value isRemoval
]

{ #category : 'tests' }
RiceMoveDetectorTest >> testVariablePulledUp [

	| move |
	self
		variableIn: oldTree
		package: 'PackageA'
		class: 'Sub'
		named: 'counter'.
	self classIn: oldTree package: 'PackageA' named: 'Super'.
	self classIn: newTree package: 'PackageA' named: 'Sub'.
	self
		variableIn: newTree
		package: 'PackageA'
		class: 'Super'
		named: 'counter'.

	self detect.

	move := (self nodeAt: #( 'PackageA' 'Super' '>Variable (instance): counter' )) value.
	self assert: move isMove.
	self assert: move originContainerName equals: 'Sub'.
	self assert: (self nodeAt: #( 'PackageA' 'Sub' '>Variable (instance): counter' )) value isMoveOrigin
]

{ #category : 'building' }
RiceMoveDetectorTest >> variableIn: aTree package: packageName class: className named: variableName [

	| classNode |
	classNode := self classIn: aTree package: packageName named: className.
	^ classNode addChild: (RiceVariableDefinition new
		   name: variableName;
		   variableType: #instance;
		   containerIceDefinition: classNode value;
		   yourself)
]
