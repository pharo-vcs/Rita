"
I check that Rita-Model stays independent of the backends and of the language of the code: it must not reference Iceberg, Monticello or libgit classes, so another backend can be added, nor the Pharo parser, because what depends on the language is asked to a `RiLanguage`.
"
Class {
	#name : 'RiModelIndependenceTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
RiModelIndependenceTest >> testModelDoesNotParsePharoCode [

	| offenders |
	offenders := (PackageOrganizer default packageNamed: 'Rita-Model') methods select: [ :method |
		             method ast variableNodes anySatisfy: [ :node | node isGlobalVariable and: [ node name beginsWith: 'OC' ] ] ].
	self assertEmpty: (offenders collect: #printString)
]

{ #category : 'tests' }
RiModelIndependenceTest >> testModelReferencesNoBackendClass [

	| offenders |
	offenders := (PackageOrganizer default packageNamed: 'Rita-Model') methods select: [ :method |
		             method ast variableNodes anySatisfy: [ :node | node isGlobalVariable and: [ #( 'Ice' 'MC' 'LGit' ) anySatisfy: [ :prefix | node name beginsWith: prefix ] ] ] ].
	self assertEmpty: (offenders collect: #printString)
]
