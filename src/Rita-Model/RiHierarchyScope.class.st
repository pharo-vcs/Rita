"
I show the untouched classes in the hierarchy of a touched class, wherever they are in the repository: its superclasses, and all its subclasses, which inherit its changes. Those in an untouched package are shown only when my kinds include #packages. A backend reads every package of both versions, which is slow on large repositories.

Instance variables:
- shownBehaviorNames: the names of the classes I show, computed from the merged tree by `#selectFrom:`.
"
Class {
	#name : 'RiHierarchyScope',
	#superclass : 'RiUnchangedEntitiesScope',
	#instVars : [
		'shownBehaviorNames'
	],
	#category : 'Rita-Model-Diff',
	#package : 'Rita-Model',
	#tag : 'Diff'
}

{ #category : 'accessing' }
RiHierarchyScope class >> label [

	^ 'Those of the same hierarchy as the touched elements'
]

{ #category : 'private' }
RiHierarchyScope >> hierarchyNamesOfChangedClassesIn: aMergedTree [
	"Answer the names of the superclasses and of the subclasses, at any depth, of the classes of aMergedTree that have changes."

	| classNodes superclassNames subclassNames names |
	classNodes := aMergedTree allChildren select: [ :node | node value definition isClassDefinition ].
	superclassNames := Dictionary new.
	subclassNames := Dictionary new.
	classNodes do: [ :node |
		(self superclassNameOf: node) ifNotNil: [ :superclassName |
			superclassNames at: node value definition name put: superclassName.
			(subclassNames at: superclassName ifAbsentPut: [ OrderedCollection new ]) add: node value definition name ] ].
	names := Set new.
	classNodes select: [ :node | node hasChanges ] thenDo: [ :node |
		| name pending |
		name := node value definition name.
		[ (name := superclassNames at: name ifAbsent: [ nil ]) isNotNil and: [ (names includes: name) not ] ] whileTrue: [ names add: name ].
		pending := OrderedCollection with: node value definition name.
		[ pending isEmpty ] whileFalse: [
			(subclassNames at: pending removeFirst ifAbsent: [ #(  ) ]) do: [ :subclassName |
				(names includes: subclassName) ifFalse: [
					names add: subclassName.
					pending add: subclassName ] ] ] ].
	^ names
]

{ #category : 'reading' }
RiHierarchyScope >> packagesToReadAmongTouched: touchedPackagesBlock all: allPackagesBlock [
	"The hierarchy of a touched class can reach any package."

	^ allPackagesBlock value
]

{ #category : 'selecting' }
RiHierarchyScope >> selectFrom: aMergedTree [

	shownBehaviorNames := self hierarchyNamesOfChangedClassesIn: aMergedTree.
	^ super selectFrom: aMergedTree
]

{ #category : 'testing' }
RiHierarchyScope >> showsUnchangedBehavior: aNode [

	^ shownBehaviorNames includes: aNode value definition name
]

{ #category : 'private' }
RiHierarchyScope >> superclassNameOf: aClassNode [

	^ aClassNode value definition propertyDefinitions detect: [ :each | each name = #superclassName ] ifFound: [ :found | found propertyValue ] ifNone: [ nil ]
]
