"
I add to a tree the definitions that the changes of Iceberg touch, read in one version. `RiIcebergDiffBuilder` sends me through each change with `#accept:`, with one importer for each version it compares.

I am a visitor of the changes of Iceberg: those of a git file go to a `RiceGitChangeImporter`, those of a package of the image to a `RiceMCPackageImporter`, and I read the project file and the properties of the repository myself.

## Variables

### Instance variables

- **parentNode** (`RiceNode`): the root of the tree I fill.
- **builder** (`RiIcebergDiffBuilder`): knows the repository and where its packages are.
- **version** (`Object`): the Iceberg version to read, a commit or the working copy.
"
Class {
	#name : 'RiceChangeImporter',
	#superclass : 'Object',
	#instVars : [
		'parentNode',
		'version',
		'builder'
	],
	#category : 'Rita-Iceberg-Changes',
	#package : 'Rita-Iceberg',
	#tag : 'Changes'
}

{ #category : 'importing' }
RiceChangeImporter >> addFileNamed: aString path: aRelativePath contents: aByteArray [ 

	| fileParentNode |

	fileParentNode := parentNode.
	aRelativePath segments allButLastDo: [ :each | 
		fileParentNode := (fileParentNode includesKey: each)
			ifTrue: [ fileParentNode / each ]
			ifFalse: [ fileParentNode addChild: (RiceDirectoryDefinition named: each path: aRelativePath parent) ].
		self assert: fileParentNode value isDirectoryDefinition ].

	fileParentNode addChild: (RiceFileDefinition
		named: aString
		path: aRelativePath
		contents: aByteArray).
]

{ #category : 'accessing' }
RiceChangeImporter >> builder: anIcebergDiffBuilder [ 
	builder := anIcebergDiffBuilder
]

{ #category : 'private' }
RiceChangeImporter >> ensureDirectoryAtPath: aPathSegments inNode: aNode [

	| firstChild |
	aPathSegments ifEmpty: [ ^ aNode ].
	firstChild := self ensureDirectoryNamed: aPathSegments first inNode: aNode.
	^ self ensureDirectoryAtPath: aPathSegments allButFirst inNode: firstChild
]

{ #category : 'private' }
RiceChangeImporter >> ensureDirectoryNamed: aName inNode: aNode [

	aNode childAt: aName ifPresent: [ :node |
		self assert: node value isDirectoryDefinition.
		^ node ].
	^ aNode addChild: (RiceDirectoryDefinition named: aName path: aNode path / aName)
]

{ #category : 'private' }
RiceChangeImporter >> ensureSourceCodeParentNodeIn: aNode [
	
	^ self
		ensureDirectoryAtPath: builder repository subdirectoryPath segments
		inNode: aNode
]

{ #category : 'accessing' }
RiceChangeImporter >> parentNode: anIcePackageNode [ 
	parentNode := anIcePackageNode
]

{ #category : 'accessing' }
RiceChangeImporter >> version: aVersion [ 
	
	version := aVersion
]

{ #category : 'visiting' }
RiceChangeImporter >> visitCypressPropertiesChange: anIceCypressPropertiesChange [ 
	
	version properties addToChangeBuilder: self
]

{ #category : 'visiting' }
RiceChangeImporter >> visitGitChange: anIceGitChange [ 

	| importer |
	importer := RiceGitChangeImporter new
		path: anIceGitChange path;
		builder: builder;
		version: version;
		yourself.
	importer importOn: parentNode.
]

{ #category : 'visiting' }
RiceChangeImporter >> visitImageChange: anIceImageChange [ 

	| importer |
	importer := RiceMCPackageImporter new
		package: anIceImageChange package;
		version: version;
		yourself.
	^ importer importOn: (self ensureSourceCodeParentNodeIn: parentNode)
]

{ #category : 'visiting' }
RiceChangeImporter >> visitMemoryChange: anIceMemoryChange [ 
	
	| importer |
	importer := RiceMCPackageImporter new
		package: anIceMemoryChange package;
		version: version;
		yourself.
	^ importer importOn: parentNode
]

{ #category : 'visiting' }
RiceChangeImporter >> visitProjectChange: anIceProjectChange [ 
	
	"Import the project file extracted from the commit without utterly post-treatment to create the new project file"
	
	version project addToChangeBuilder: self
]
