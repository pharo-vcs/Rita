"
I mark the commit a tag points to.

## Variables

### Instance variables

- **name** (`String`): the name of the tag.
"
Class {
	#name : 'RiTagMark',
	#superclass : 'RiMark',
	#instVars : [
		'name'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'instance creation' }
RiTagMark class >> name: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'visiting' }
RiTagMark >> accept: aVisitor [
	^ aVisitor visitTagMark: self
]

{ #category : 'accessing' }
RiTagMark >> description [
	^ self name surroundedBySingleQuotes, ' tag'
]

{ #category : 'testing' }
RiTagMark >> isTagMark [
	^ true
]

{ #category : 'accessing' }
RiTagMark >> name [

	^ name
]

{ #category : 'initialization' }
RiTagMark >> name: aString [

	name := aString
]

{ #category : 'printing' }
RiTagMark >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: '(';
		nextPutAll: self name;
		nextPutAll: ')'
]
