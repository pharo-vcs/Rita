"
I check the commits found by a `RiCommitSearch` on the scripted history of `RiDiffQueryFixture`.

The initial commit is the root. Commit 1 adds class A with the methods one and two in RiMockPackage1, 2 adds class B, 3 adds the method initialize and changes one, 4 removes B, initialize and one, 5 changes .properties, 6 adds class C in RiMockPackage2 and 7 adds README.md and two files in resources.

## Variables

### Instance variables

- **fixture** (`RiDiffQueryFixture`): the scripted history, committed in the repository of the test.
"
Class {
	#name : 'RiIcebergCommitSearchTest',
	#superclass : 'RiTestCase',
	#instVars : [
		'fixture'
	],
	#category : 'Rita-Iceberg-Tests-Search',
	#package : 'Rita-Iceberg-Tests',
	#tag : 'Search'
}

{ #category : 'helpers' }
RiIcebergCommitSearchTest >> assertSearch: aRiCommitSearch findsExactly: aCollectionOfIceCommits [

	| ids |
	ids := self idsMatching: aRiCommitSearch.
	self assert: ids size equals: aCollectionOfIceCommits size.
	self assertCollection: ids hasSameElements: (aCollectionOfIceCommits collect: [ :each | each id ])
]

{ #category : 'helpers' }
RiIcebergCommitSearchTest >> idsMatching: aRiCommitSearch [

	^ (fixture riRepository commitsMatching: aRiCommitSearch) collect: [ :each | each id ]
]

{ #category : 'running' }
RiIcebergCommitSearchTest >> setUp [

	super setUp.
	fixture := RiDiffQueryFixture on: self repository
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testAuthorMatchesTheNameOrTheEmailIgnoringTheCase [

	| commit |
	commit := fixture riRepository commits first.
	self
		assert: (self idsMatching: (RiCommitSearch new
			  author: commit authorName asUppercase;
			  yourself)) size
		equals: fixture riRepository commits size.
	self
		assert: (self idsMatching: (RiCommitSearch new
			  author: commit authorEmail asUppercase;
			  yourself)) size
		equals: fixture riRepository commits size.
	self assertEmpty: (self idsMatching: (RiCommitSearch new
		  author: 'nobody-has-this-name';
		  yourself))
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testChangedFilePathsAreThoseOfTheDiffWithTheFirstParent [

	| paths |
	paths := (fixture riRepository commitAtSha: fixture commit7 id) changedFilePaths.
	self assertCollection: paths hasSameElements: #( 'README.md' 'resources/a.txt' 'resources/b.txt' ).
	self assert: paths size equals: 3
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testClassFilterIgnoresTheCase [

	self
		assertSearch: (RiCommitSearch new
			 className: 'a';
			 yourself)
		findsExactly: {
			fixture commit1.
			fixture commit3.
			fixture commit4 }.
	self
		assertSearch: (RiCommitSearch new
			 className: 'B';
			 yourself)
		findsExactly: {
			fixture commit2.
			fixture commit4 }
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testCommitIdMatchesAPartOfTheIdIgnoringTheCase [

	self
		assertSearch: (RiCommitSearch new
			 commitId: (fixture commit3 id first: 10) asUppercase;
			 yourself)
		findsExactly: { fixture commit3 }
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testEmptySearchMatchesNoCommit [

	self assertEmpty: (self idsMatching: RiCommitSearch new)
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testFileFilterMatchesAPartOfThePathIgnoringTheCase [

	self
		assertSearch: (RiCommitSearch new
			 fileName: 'README';
			 yourself)
		findsExactly: { fixture commit7 }.
	self
		assertSearch: (RiCommitSearch new
			 fileName: 'RESOURCES/b.TXT';
			 yourself)
		findsExactly: { fixture commit7 }.
	self
		assertSearch: (RiCommitSearch new
			 fileName: 'a.class.st';
			 yourself)
		findsExactly: {
			fixture commit1.
			fixture commit3.
			fixture commit4 }
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testFiltersAreComposed [

	self
		assertSearch: (RiCommitSearch new
			 className: 'a';
			 message: '3';
			 yourself)
		findsExactly: { fixture commit3 }.
	self assertEmpty: (self idsMatching: (RiCommitSearch new
		  className: 'a';
		  fileName: 'readme';
		  yourself))
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testMessageMatchesAPartOfTheMessageIgnoringTheCase [

	self
		assertSearch: (RiCommitSearch new
			 message: '7';
			 yourself)
		findsExactly: { fixture commit7 }.
	self
		assert: (self idsMatching: (RiCommitSearch new
			  message: 'INITIAL COMMIT';
			  yourself)) size
		equals: 1
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testMethodAloneMatchesTheMethodsOfEveryClass [

	self
		assertSearch: (RiCommitSearch new
			 methodSelector: 'ONE';
			 yourself)
		findsExactly: {
			fixture commit1.
			fixture commit3.
			fixture commit4 }.
	self
		assertSearch: (RiCommitSearch new
			 methodSelector: 'Initialize';
			 yourself)
		findsExactly: {
			fixture commit3.
			fixture commit4 }
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testMethodWithAClassOrAPackageOnlyMatchesTheMethodsOfThem [

	self
		assertSearch: (RiCommitSearch new
			 methodSelector: 'one';
			 className: 'a';
			 yourself)
		findsExactly: {
			fixture commit1.
			fixture commit3.
			fixture commit4 }.
	self
		assertSearch: (RiCommitSearch new
			 methodSelector: 'one';
			 packageName: 'mockpackage1';
			 yourself)
		findsExactly: {
			fixture commit1.
			fixture commit3.
			fixture commit4 }.
	self assertEmpty: (self idsMatching: (RiCommitSearch new
		  methodSelector: 'one';
		  className: 'B';
		  yourself)).
	self assertEmpty: (self idsMatching: (RiCommitSearch new
		  methodSelector: 'one';
		  packageName: 'mockpackage2';
		  yourself))
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testPackageFilterIgnoresTheCase [

	self
		assertSearch: (RiCommitSearch new
			 packageName: 'MOCKPACKAGE2';
			 yourself)
		findsExactly: { fixture commit6 }.
	self
		assertSearch: (RiCommitSearch new
			 packageName: 'mockpackage1';
			 yourself)
		findsExactly: {
			fixture commit1.
			fixture commit2.
			fixture commit3.
			fixture commit4 }
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testRootCommitChangesNoFilePath [

	self assertEmpty: fixture riRepository rootCommit changedFilePaths
]

{ #category : 'tests' }
RiIcebergCommitSearchTest >> testRootCommitNeverMatchesAChangeFilter [
	"Only the root commit writes package.st files, and it has no parent to be compared with."

	self assertEmpty: (self idsMatching: (RiCommitSearch new
		  fileName: 'package.st';
		  yourself))
]
