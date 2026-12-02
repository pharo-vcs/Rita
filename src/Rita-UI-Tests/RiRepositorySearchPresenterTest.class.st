"
I check that `RiRepositorySearchPresenter` starts empty, rejects an empty search, and gives its fields to the `RiCommitSearch` it builds.

## Variables

### Instance variables

- **presenter** (`RiRepositorySearchPresenter`): the dialog under test.
"
Class {
	#name : 'RiRepositorySearchPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter'
	],
	#category : 'Rita-UI-Tests-Spec2-Search',
	#package : 'Rita-UI-Tests',
	#tag : 'Spec2-Search'
}

{ #category : 'helpers' }
RiRepositorySearchPresenterTest >> fillInputNamed: anInstanceVariableName with: aString [

	(presenter instVarNamed: anInstanceVariableName) text: aString
]

{ #category : 'running' }
RiRepositorySearchPresenterTest >> setUp [

	super setUp.
	presenter := RiRepositorySearchPresenter newApplication: SpApplication new
]

{ #category : 'tests' }
RiRepositorySearchPresenterTest >> testEmptyDialogIsRejected [

	| reasons |
	reasons := OrderedCollection new.

	presenter checkIfInvalid: [ :reason | reasons add: reason ].

	self assert: reasons size equals: 1.
	self assert: presenter search isEmpty
]

{ #category : 'tests' }
RiRepositorySearchPresenterTest >> testFilledDialogIsAccepted [

	| reasons |
	reasons := OrderedCollection new.
	self fillInputNamed: #methodInput with: 'initialize'.

	presenter checkIfInvalid: [ :reason | reasons add: reason ].

	self assertEmpty: reasons
]

{ #category : 'tests' }
RiRepositorySearchPresenterTest >> testFilledFieldsAreGivenToTheSearch [

	| search |
	#( #commitIdInput #messageInput #authorInput #fileNameInput #packageInput #classInput #methodInput ) doWithIndex: [ :inputName :index | self fillInputNamed: inputName with: index printString ].

	search := presenter search.

	self assert: search commitId equals: '1'.
	self assert: search message equals: '2'.
	self assert: search author equals: '3'.
	self assert: search fileName equals: '4'.
	self assert: search packageName equals: '5'.
	self assert: search className equals: '6'.
	self assert: search methodSelector equals: '7'
]

{ #category : 'tests' }
RiRepositorySearchPresenterTest >> testWindowHasATitle [

	self assert: presenter windowTitle equals: 'Search commits'
]
