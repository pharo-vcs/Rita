"
I am a range of the text of a `RiUnifiedStringDiff`, with the kind of change it shows. I stand for a whole line, or for a part of a line that changed.

## Implementation Notes

The end of a range depends on what it stands for: the index of the line ending for a line, the index after the last character for a part of a line.

## Variables

### Instance variables

- **string** (`String`): the text of the range, without line ending for a line.
- **kind** (`Symbol`): `#insert`, `#remove` or `#match`.
- **from** (`Integer`): the index of the first character in the unified string.
- **to** (`Integer`): the index of the end in the unified string.
"
Class {
	#name : 'RiLinesJoin',
	#superclass : 'Object',
	#instVars : [
		'string',
		'kind',
		'to',
		'from'
	],
	#category : 'Rita-Model-Diff',
	#package : 'Rita-Model',
	#tag : 'Diff'
}

{ #category : 'instance creation' }
RiLinesJoin class >> from: anIndex to: anotherIndex kind: aSymbol string: aString [
	^ self basicNew
		initializeFrom: anIndex to: anotherIndex kind: aSymbol string: aString;
		yourself
]

{ #category : 'accessing' }
RiLinesJoin >> diffString [
	^ string
]

{ #category : 'accessing' }
RiLinesJoin >> fromIndex [
	^ from
]

{ #category : 'initialization' }
RiLinesJoin >> initializeFrom: anIndex to: anotherIndex kind: aSymbol string: aString [
	self initialize.
	from := anIndex.
	to := anotherIndex.
	string := aString.
	kind := aSymbol
]

{ #category : 'accessing' }
RiLinesJoin >> kindSymbol [
	^ kind
]

{ #category : 'printing' }
RiLinesJoin >> printOn: aStream [
	"Append a sequence of characters to aStream that identify the receiver."

	super printOn: aStream.
	aStream
		nextPutAll: '(';
		print: kind;
		space;
		print: from;
		nextPutAll: ' to ';
		print: to;
		nextPutAll: ')'


]

{ #category : 'accessing' }
RiLinesJoin >> toIndex [
	^ to
]
