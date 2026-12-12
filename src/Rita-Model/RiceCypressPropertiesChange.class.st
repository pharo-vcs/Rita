"
I represent a change of the properties file of a repository, which tells the format of its code.

I come with the copy of the diff metamodel of Iceberg. Nothing in Rita creates me: the Iceberg backend gives its own change, which sends the same `#visitCypressPropertiesChange:` to its visitor.
"
Class {
	#name : 'RiceCypressPropertiesChange',
	#superclass : 'RiceChange',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiceCypressPropertiesChange >> accept: anIceChangeImporter [ 
	
	anIceChangeImporter visitCypressPropertiesChange: self
]

{ #category : 'displaying' }
RiceCypressPropertiesChange >> displayingProgressString [
	^ 'Comparing Cypress changes'
]
