"
I tell which untouched elements, those without changes, a diff shows next to its changes, so that a user sees what the changes touch in the rest of the system. My subclasses are the choices of the setting ""Untouched elements to show"" of `RiSettings`, and my `#kinds` are those of its setting ""Kinds of untouched elements to show"": #packages, #classes (classes, traits and extensions), #methods and #properties (the properties of a class, such as its superclass, and its variables).

I know nothing of the backend that builds the diff. I answer it two things:
- `#packagesToReadAmongTouched:all:`: the packages it must read whole, none, the touched ones or all of them, so that the untouched elements are in its tree. `RiceUntouchedPackagesReader` asks it for Iceberg;
- `#selectFrom:`: the tree to show, out of the tree of what it read. It keeps every change and its parents, and the untouched elements of my kinds that I choose: the classes with `#showsUnchangedBehavior:`, the methods and properties of a touched class only, and the untouched packages only with #packages, which drops everything inside an untouched package without it.

An untouched class, trait or extension is a leaf of the tree: its methods are not shown.

Instance variables:
- kinds: the kinds of untouched elements I show, #packages and #classes by default.
"
Class {
	#name : 'RiUnchangedEntitiesScope',
	#superclass : 'Object',
	#instVars : [
		'kinds'
	],
	#category : 'Rita-Model-Diff',
	#package : 'Rita-Model',
	#tag : 'Diff'
}

{ #category : 'accessing' }
RiUnchangedEntitiesScope class >> choices [
	"Answer my subclasses in the order the setting lists them."

	^ {
		  RiNoUnchangedEntitiesScope.
		  RiHierarchyScope.
		  RiChangedPackagesScope.
		  RiRepositoryScope }
]

{ #category : 'defaults' }
RiUnchangedEntitiesScope class >> defaultKinds [

	^ #( #packages #classes )
]

{ #category : 'testing' }
RiUnchangedEntitiesScope class >> isAbstract [

	^ self == RiUnchangedEntitiesScope
]

{ #category : 'accessing' }
RiUnchangedEntitiesScope class >> label [

	^ self subclassResponsibility
]

{ #category : 'testing' }
RiUnchangedEntitiesScope >> foldsUnchangedPackages [
	"Answer whether the packages without changes start folded."

	^ false
]

{ #category : 'initialization' }
RiUnchangedEntitiesScope >> initialize [

	super initialize.
	kinds := Set withAll: self class defaultKinds
]

{ #category : 'testing' }
RiUnchangedEntitiesScope >> isBehavior: aNode [

	| definition |
	definition := aNode value definition.
	^ definition isClassDefinition or: [ definition isTraitDefinition or: [ definition isExtensionDefinition ] ]
]

{ #category : 'testing' }
RiUnchangedEntitiesScope >> keepsUnchangedNode: aNode [
	"Answer whether aNode, which has no change of its own, is shown even when none of its children is."

	| definition |
	definition := aNode value definition.
	(self isBehavior: aNode) ifTrue: [ ^ (self shows: #classes) and: [ self showsUnchangedBehavior: aNode ] ].
	definition isMethodDefinition ifTrue: [ ^ (self shows: #methods) and: [ aNode parent hasChanges ] ].
	(definition isVariableDefinition or: [ definition isPropertyDefinition ]) ifTrue: [ ^ (self shows: #properties) and: [ aNode parent hasChanges ] ].
	^ definition isPackageDefinition and: [ (self shows: #packages) and: [ self showsEmptyUntouchedPackages ] ]
]

{ #category : 'accessing' }
RiUnchangedEntitiesScope >> kinds [
	"Answer the kinds of untouched elements I show, among #packages, #classes, #methods and #properties."

	^ kinds
]

{ #category : 'accessing' }
RiUnchangedEntitiesScope >> kinds: aCollection [

	kinds := aCollection asSet
]

{ #category : 'reading' }
RiUnchangedEntitiesScope >> packagesToReadAmongTouched: touchedPackagesBlock all: allPackagesBlock [
	"Answer the packages a backend must read whole for me to find the untouched elements I show: none, those touchedPackagesBlock answers, or those allPackagesBlock answers. The blocks let a backend compute only what I ask for."

	^ self subclassResponsibility
]

{ #category : 'selecting' }
RiUnchangedEntitiesScope >> selectFrom: aMergedTree [
	"Answer a copy of aMergedTree with only its changes, the entities without changes I show, and their parents."

	^ self selectedCopyOf: aMergedTree ifNone: [ aMergedTree class value: aMergedTree value ]
]

{ #category : 'selecting' }
RiUnchangedEntitiesScope >> selectedCopyOf: aNode ifNone: aBlock [
	"Answer a copy of aNode with the children I keep, or the value of aBlock when I keep neither aNode nor any of its children. An untouched class keeps no children, and an untouched package is dropped with its contents unless I show the untouched packages."

	| children copy |
	(aNode value definition isPackageDefinition and: [ aNode hasChanges not and: [ (self shows: #packages) not ] ]) ifTrue: [ ^ aBlock value ].
	children := ((self isBehavior: aNode) and: [ aNode hasChanges not ])
		            ifTrue: [ #(  ) ]
		            ifFalse: [ aNode children collect: [ :child | self selectedCopyOf: child ifNone: [ nil ] ] thenSelect: [ :each | each isNotNil ] ].
	(children isNotEmpty or: [ aNode value hasChanges or: [ self keepsUnchangedNode: aNode ] ]) ifFalse: [ ^ aBlock value ].
	copy := aNode class value: aNode value.
	children do: [ :each | copy addNode: each ].
	^ copy
]

{ #category : 'testing' }
RiUnchangedEntitiesScope >> shows: aKind [

	^ kinds includes: aKind
]

{ #category : 'testing' }
RiUnchangedEntitiesScope >> showsEmptyUntouchedPackages [
	"Answer whether I show the untouched packages even when none of their elements is shown."

	^ false
]

{ #category : 'testing' }
RiUnchangedEntitiesScope >> showsUnchangedBehavior: aNode [
	"Answer whether I show aNode, a class, a trait or an extension without changes."

	^ self subclassResponsibility
]
