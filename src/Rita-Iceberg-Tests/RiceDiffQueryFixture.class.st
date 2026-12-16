"
I build, in a given Iceberg repository, a scripted history of 7 commits used by RiceDiffQueryTest.
The repository content is written directly as Tonel files and committed through the git index, so no class is created in the image.
The history is: 1 adds class A with two methods in the first package, 2 adds class B, 3 adds an instance variable and methods to A, 4 removes B and some of A, 5 changes the repository properties, 6 adds class C in the second package, 7 adds some plain files.

## Variables

### Instance variables

- **repository** (`IceLibgitRepository`): the repository of the test, in which I write and commit the files.
- **commit1 to commit7** (`IceGitCommit`): the commits of the history, set by `RiceDiffQueryFixture>>#build`.
- **riRepository** (`RiceRepository`): the repository as Rita sees it, created and processed when first asked: commit before asking it.
- **lastCommit** (`IceGitCommit`): the parent of the next commit, nil before the first one.
"
Class {
	#name : 'RiceDiffQueryFixture',
	#superclass : 'Object',
	#instVars : [
		'repository',
		'commit1',
		'commit2',
		'commit3',
		'commit4',
		'commit5',
		'commit6',
		'commit7',
		'riRepository',
		'lastCommit'
	],
	#category : 'Rita-Iceberg-Tests-Support',
	#package : 'Rita-Iceberg-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
RiceDiffQueryFixture class >> on: anIceRepository [
	"Answer a fixture whose scripted history is already committed in anIceRepository, an empty repository."

	^ self new
		  repository: anIceRepository;
		  build;
		  yourself
]

{ #category : 'running' }
RiceDiffQueryFixture >> build [
	"Commit the skeleton of a Tonel repository with two packages, then the 7 scripted commits"

	self writeSkeleton.
	self commitWithMessage: 'Initial commit'.

	"Additions"
	self
		writeClassNamed: 'A'
		inPackage: self packageName1
		instanceVariables: #(  )
		methods: {
			('one' -> '^1').
			('two' -> '^2') }.
	commit1 := self commitWithMessage: '1'.

	"Add a new class"
	self
		writeClassNamed: 'B'
		inPackage: self packageName1
		instanceVariables: #(  )
		methods: #(  ).
	commit2 := self commitWithMessage: '2'.

	"Modify class definition"
	self
		writeClassNamed: 'A'
		inPackage: self packageName1
		instanceVariables: #( 'i' )
		methods: {
			('initialize' -> 'i:=1').
			('one' -> '^i').
			('two' -> '^2') }.
	commit3 := self commitWithMessage: '3'.

	"Removal of slot and methods"
	self removeFileAt: self packageName1 , '/B.class.st'.
	self
		writeClassNamed: 'A'
		inPackage: self packageName1
		instanceVariables: #(  )
		methods: { ('two' -> '^2') }.
	commit4 := self commitWithMessage: '4'.

	"Modify file"
	self writeFileAt: '.properties' with: '{' , String lf , '	''hello'' : ''hola'',' , String lf , '	#format : #tonel' , String lf , '}'.
	commit5 := self commitWithMessage: '5'.

	"Add class in another package"
	self
		writeClassNamed: 'C'
		inPackage: self packageName2
		instanceVariables: #(  )
		methods: #(  ).
	commit6 := self commitWithMessage: '6'.

	"Add some files"
	self writeFileAt: 'README.md' with: '# Title'.
	self writeFileAt: 'resources/a.txt' with: 'content for a'.
	self writeFileAt: 'resources/b.txt' with: 'content for b'.
	commit7 := self commitWithMessage: '7'
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> commit1 [
	^ commit1
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> commit2 [
	^ commit2
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> commit3 [
	^ commit3
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> commit4 [
	^ commit4
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> commit5 [
	^ commit5
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> commit6 [
	^ commit6
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> commit7 [
	^ commit7
]

{ #category : 'private' }
RiceDiffQueryFixture >> commitWithMessage: aString [

	lastCommit := repository commitIndexWithMessage: aString andParents: (lastCommit ifNil: [ #(  ) ] ifNotNil: [ :commit | { commit } ]).
	^ lastCommit
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> packageName1 [

	^ 'RiMockPackage1'
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> packageName2 [

	^ 'RiMockPackage2'
]

{ #category : 'private' }
RiceDiffQueryFixture >> removeFileAt: pathString [

	| file |
	file := repository location / pathString.
	file ensureDelete.
	repository index addPath: (file relativeTo: repository location)
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> repository: anIceRepository [

	repository := anIceRepository
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> riCommit1 [

	^ self riRepository commitAtSha: commit1 id
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> riCommit2 [

	^ self riRepository commitAtSha: commit2 id
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> riCommit5 [

	^ self riRepository commitAtSha: commit5 id
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> riCommit6 [

	^ self riRepository commitAtSha: commit6 id
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> riCommit7 [

	^ self riRepository commitAtSha: commit7 id
]

{ #category : 'accessing' }
RiceDiffQueryFixture >> riRepository [

	^ riRepository ifNil: [
		riRepository := RiceRepository iceRepository: repository.
		riRepository process.
		riRepository ]

]

{ #category : 'private' }
RiceDiffQueryFixture >> tonelClassNamed: className inPackage: packageName instanceVariables: instanceVariableNames methods: selectorsAndBodies [

	^ String streamContents: [ :stream |
		  stream
			  << 'Class {';
			  lf.
		  (stream tab << '#name : ''' << className)
			  << ''',';
			  lf.
		  stream tab
			  << '#superclass : ''Object'',';
			  lf.
		  instanceVariableNames ifNotEmpty: [
			  stream tab
				  << '#instVars : [';
				  lf.
			  instanceVariableNames do: [ :name |
				  stream
					  tab;
					  tab.
				  (stream << '''' << name)
					  << '''';
					  lf ].
			  stream tab
				  << '],';
				  lf ].
		  (stream tab << '#category : ''' << packageName)
			  << ''',';
			  lf.
		  (stream tab << '#package : ''' << packageName)
			  << '''';
			  lf.
		  stream
			  << '}';
			  lf.
		  selectorsAndBodies do: [ :each |
			  stream lf.
			  stream
				  << '{ #category : ''as yet unclassified'' }';
				  lf.
			  (stream << className << ' >> ' << each key << ' [ ')
				  << each value;
				  lf.
			  stream
				  << ']';
				  lf ] ]
]

{ #category : 'private' }
RiceDiffQueryFixture >> writeClassNamed: className inPackage: packageName instanceVariables: instanceVariableNames methods: selectorsAndBodies [

	self writeFileAt: packageName , '/' , className , '.class.st' with: (self
		 tonelClassNamed: className
		 inPackage: packageName
		 instanceVariables: instanceVariableNames
		 methods: selectorsAndBodies)
]

{ #category : 'private' }
RiceDiffQueryFixture >> writeFileAt: pathString with: aString [

	| file |
	file := repository location / pathString.
	file ensureDelete.
	file ensureCreateFile writeStreamDo: [ :stream | stream << aString ].
	repository index addPath: (file relativeTo: repository location)
]

{ #category : 'running' }
RiceDiffQueryFixture >> writeSkeleton [
	"Write, without committing them, the files of a Tonel repository with two empty packages."

	self writeFileAt: '.project' with: '{' , String lf , '	''srcDirectory'' : ''''' , String lf , '}'.
	self writeFileAt: '.properties' with: '{' , String lf , '	#format : #tonel' , String lf , '}'.
	{
		self packageName1.
		self packageName2 } do: [ :packageName | self writeFileAt: packageName , '/package.st' with: 'Package { #name : ''' , packageName , ''' }' , String lf ]
]
