"
I am the author or the committer of a commit: who, and when. A `RiCommit` answers me, and its backend creates me with `#name:email:dateAndTime:`.

Two signatures are equal when they have the same name, email and date, so that the UI can tell when a commit was written and committed by the same person at the same time.

## Variables

### Instance variables

- **name** (`String`): the name of the person.
- **email** (`String`): the email of the person.
- **dateAndTime** (`DateAndTime`): when the person signed.
"
Class {
	#name : 'RiSignature',
	#superclass : 'Object',
	#instVars : [
		'name',
		'email',
		'dateAndTime'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'instance creation' }
RiSignature class >> name: aString email: anEmailString dateAndTime: aDateAndTime [

	^ self new
		  name: aString;
		  email: anEmailString;
		  dateAndTime: aDateAndTime;
		  yourself
]

{ #category : 'comparing' }
RiSignature >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ name = anObject name and: [ email = anObject email and: [ dateAndTime = anObject dateAndTime ] ]
]

{ #category : 'accessing' }
RiSignature >> dateAndTime [

	^ dateAndTime
]

{ #category : 'accessing' }
RiSignature >> dateAndTime: aDateAndTime [

	dateAndTime := aDateAndTime
]

{ #category : 'accessing' }
RiSignature >> email [

	^ email
]

{ #category : 'accessing' }
RiSignature >> email: aString [

	email := aString
]

{ #category : 'comparing' }
RiSignature >> hash [

	^ (name hash bitXor: email hash) bitXor: dateAndTime hash
]

{ #category : 'accessing' }
RiSignature >> name [

	^ name
]

{ #category : 'accessing' }
RiSignature >> name: aString [

	name := aString
]

{ #category : 'printing' }
RiSignature >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: '(';
		nextPutAll: name asString;
		nextPutAll: ')'
]
