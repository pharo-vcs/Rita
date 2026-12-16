"
I check the contents that the operations of a diff give to the source panel of Rita.
The panel shows the current contents of the selected entity, so an added entity must not be shown empty.
"
Class {
	#name : 'RiOperationContentsTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
RiOperationContentsTest >> methodDefinitionWithSource: aString [

	^ RiMethodDefinition
		  className: #Foo
		  classIsMeta: false
		  protocol: 'tests'
		  name: #foo
		  sourceCode: aString
]

{ #category : 'tests' }
RiOperationContentsTest >> testAdditionShowsTheAddedContents [

	| operation |
	operation := RiAddition definition: (self methodDefinitionWithSource: 'foo ^ 1').

	self assert: operation contents equals: operation definition contents.
	self denyEmpty: operation contents.
	self assertEmpty: operation oldContents.
	self assert: operation newContents equals: operation contents
]

{ #category : 'tests' }
RiOperationContentsTest >> testModificationShowsTheNewContentsAndKeepsTheOldOnes [

	| operation |
	operation := RiModification newDefinition: (self methodDefinitionWithSource: 'foo ^ 2') oldDefinition: (self methodDefinitionWithSource: 'foo ^ 1').

	self assert: operation contents equals: operation newContents.
	self assert: operation newContents equals: operation definition contents.
	self assert: operation oldContents equals: operation oldDefinition contents.
	self deny: operation newContents equals: operation oldContents
]

{ #category : 'tests' }
RiOperationContentsTest >> testNoModificationShowsTheContents [

	| operation |
	operation := RiNoModification definition: (self methodDefinitionWithSource: 'foo ^ 1').

	self denyEmpty: operation contents.
	self assert: operation newContents equals: operation oldContents
]

{ #category : 'tests' }
RiOperationContentsTest >> testRemovalShowsTheRemovedContents [

	| operation |
	operation := RiRemoval definition: (self methodDefinitionWithSource: 'foo ^ 1').

	self assert: operation contents equals: operation definition contents.
	self denyEmpty: operation contents.
	self assertEmpty: operation newContents.
	self assert: operation oldContents equals: operation contents
]
