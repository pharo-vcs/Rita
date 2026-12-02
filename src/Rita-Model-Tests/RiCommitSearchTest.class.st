"
I check when a `RiCommitSearch` is empty, because an empty search must not match every commit. How a search matches commits is checked by `RiIcebergCommitSearchTest`, which needs real commits.
"
Class {
	#name : 'RiCommitSearchTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
RiCommitSearchTest >> testFilledFilterMakesTheSearchNotEmpty [

	#( #commitId: #message: #author: #fileName: #packageName: #className: #methodSelector: ) do: [ :selector |
		self denyEmpty: (RiCommitSearch new
			 perform: selector with: 'x';
			 yourself) ]
]

{ #category : 'tests' }
RiCommitSearchTest >> testNewSearchIsEmpty [

	self assertEmpty: RiCommitSearch new
]

{ #category : 'tests' }
RiCommitSearchTest >> testSearchWithOnlyBlankFiltersIsEmpty [

	self assertEmpty: (RiCommitSearch new
		 message: '   ';
		 author: String tab;
		 yourself)
]
