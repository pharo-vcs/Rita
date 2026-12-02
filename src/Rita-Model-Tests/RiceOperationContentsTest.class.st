"
I check the contents that the operations of a diff give to the source panel of Rita.
The panel shows the current contents of the selected entity, so an added entity must not be shown empty.
"
Class {
	#name : 'RiceOperationContentsTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'helpers' }
RiceOperationContentsTest >> methodDefinitionWithSource: aString [

	^ RiceMethodDefinition
		  className: #Foo
		  classIsMeta: false
		  protocol: 'tests'
		  name: #foo
		  sourceCode: aString
]

{ #category : 'tests' }
RiceOperationContentsTest >> testAdditionShowsTheAddedContents [

	| operation |
	operation := RiceAddition definition: (self methodDefinitionWithSource: 'foo ^ 1').

	self assert: operation contents equals: operation definition contents.
	self denyEmpty: operation contents.
	self assertEmpty: operation oldContents.
	self assert: operation newContents equals: operation contents
]

{ #category : 'tests' }
RiceOperationContentsTest >> testModificationShowsTheNewContentsAndKeepsTheOldOnes [

	| operation |
	operation := RiceModification newDefinition: (self methodDefinitionWithSource: 'foo ^ 2') oldDefinition: (self methodDefinitionWithSource: 'foo ^ 1').

	self assert: operation contents equals: operation newContents.
	self assert: operation newContents equals: operation definition contents.
	self assert: operation oldContents equals: operation oldDefinition contents.
	self deny: operation newContents equals: operation oldContents
]

{ #category : 'tests' }
RiceOperationContentsTest >> testNoModificationShowsTheContents [

	| operation |
	operation := RiceNoModification definition: (self methodDefinitionWithSource: 'foo ^ 1').

	self denyEmpty: operation contents.
	self assert: operation newContents equals: operation oldContents
]

{ #category : 'tests' }
RiceOperationContentsTest >> testRemovalShowsTheRemovedContents [

	| operation |
	operation := RiceRemoval definition: (self methodDefinitionWithSource: 'foo ^ 1').

	self assert: operation contents equals: operation definition contents.
	self denyEmpty: operation contents.
	self assertEmpty: operation newContents.
	self assert: operation oldContents equals: operation contents
]
