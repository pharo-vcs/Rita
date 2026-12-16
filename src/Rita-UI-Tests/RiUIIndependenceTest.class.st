"
I check that the UI and the model know no backend, so that a backend other than Iceberg can fill them. They must neither reference a class of a backend, nor send a message that only a backend implements.

The second rule finds what the references do not: a method that asks its argument something that only an object of Iceberg understands.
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

	^ #( 'Rita-UI' 'Rita-Model' 'Rita-Roassal3' ) flatCollect: [ :name | (PackageOrganizer default packageNamed: name) methods ]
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
