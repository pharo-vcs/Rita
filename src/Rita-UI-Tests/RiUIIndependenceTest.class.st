"
I check that the UI and the model it navigates know no backend, so that a backend other than Iceberg can fill them. They must neither reference a class of a backend, nor send a message that only a backend implements.

The second rule finds what the references do not: a method that asks its argument something that only an object of Iceberg understands.

I do not check the model of the diffs, the `Rice*` classes and `RiDiffQuery`, which still reads the versions of Iceberg.
"
Class {
	#name : 'RiUIIndependenceTest',
	#superclass : 'TestCase',
	#category : 'Rita-UI-Tests-Support',
	#package : 'Rita-UI-Tests',
	#tag : 'Support'
}

{ #category : 'helpers' }
RiUIIndependenceTest >> backendPackages [

	^ PackageOrganizer default packages select: [ :package | self isBackendPackageName: package name ]
]

{ #category : 'helpers' }
RiUIIndependenceTest >> checkedMethods [
	"Answer the methods of the UI, and those of the classes of the model about the repositories and the search."

	| checkedMethods |
	checkedMethods := OrderedCollection withAll: (PackageOrganizer default packageNamed: 'Rita-UI') methods.
	(PackageOrganizer default packageNamed: 'Rita-Model') tags select: [ :tag | #( Core Search ) includes: tag name ] thenDo: [ :tag |
		tag classes do: [ :class |
			checkedMethods
				addAll: class methods;
				addAll: class class methods ] ].
	^ checkedMethods
]

{ #category : 'testing' }
RiUIIndependenceTest >> isBackendPackageName: aString [

	^ #( 'Iceberg' 'Monticello' 'LibGit' 'Rita-Iceberg' ) anySatisfy: [ :prefix | aString beginsWith: prefix ]
]

{ #category : 'tests' }
RiUIIndependenceTest >> testNoMessageThatOnlyABackendImplements [

	| backendSelectors backendOnlySelectors offenders |
	backendSelectors := (self backendPackages flatCollect: [ :package | package methods collect: [ :method | method selector ] ]) asSet.
	backendOnlySelectors := (self checkedMethods flatCollect: [ :method | method messages select: [ :selector | backendSelectors includes: selector ] ]) asSet select: [ :selector |
		                        selector implementors allSatisfy: [ :method | self isBackendPackageName: method package name ] ].
	offenders := self checkedMethods select: [ :method | method messages anySatisfy: [ :selector | backendOnlySelectors includes: selector ] ].

	self assertEmpty: (offenders collect: [ :method | method printString ])
]

{ #category : 'tests' }
RiUIIndependenceTest >> testNoReferenceToABackendClass [

	| backendClassNames offenders |
	backendClassNames := (self backendPackages flatCollect: [ :package | package definedClasses collect: [ :class | class name ] ]) asSet.
	offenders := self checkedMethods select: [ :method | method ast variableNodes anySatisfy: [ :node | node isGlobalVariable and: [ backendClassNames includes: node name asSymbol ] ] ].

	self assertEmpty: (offenders collect: [ :method | method printString ])
]
