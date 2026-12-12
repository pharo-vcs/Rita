"
I am the container of rows of the tree of a diff. I tell which row the mouse enters or leaves, which FastTable does not do, so that the canvas highlights the matching shape.

`FTTableMorph>>#beRitaContainer` puts me in place of the container of a table that is already built.

## Implementation Notes

FastTable creates its rows itself, so each time it updates the visible ones I change their class to `RiFTTableRowMorph` and give them their index. I rely on internals of FastTable, which can change with the version of Pharo.

## Variables

### Instance variables

- **valuableForMouseEnter** (`BlockClosure`): evaluated with the index of the row the mouse enters.
- **valuableForMouseLeave** (`BlockClosure`): evaluated with the index of the row the mouse leaves.
"
Class {
	#name : 'RiFTTableContainer',
	#superclass : 'FTTableContainerMorph',
	#instVars : [
		'valuableForMouseEnter',
		'valuableForMouseLeave'
	],
	#category : 'Rita-UI-FastTable',
	#package : 'Rita-UI',
	#tag : 'FastTable'
}

{ #category : 'accessing' }
RiFTTableContainer >> blockForMouseEnter: anObject [
	valuableForMouseEnter := anObject
]

{ #category : 'accessing' }
RiFTTableContainer >> blockForMouseLeave: anObject [
	valuableForMouseLeave := anObject
]

{ #category : 'updating' }
RiFTTableContainer >> transformRow: morph index: rowIndex [

	RiFTTableRowMorph adoptInstance: morph.
	morph
		valuableForMouseEnter:
			(MessageSend
				receiver: valuableForMouseEnter
				selector: #value:
				argument: rowIndex);
		valuableForMouseLeave:
			(MessageSend
				receiver: valuableForMouseLeave
				selector: #value:
				argument: rowIndex)
]

{ #category : 'updating' }
RiFTTableContainer >> updateExposedRows [
	super updateExposedRows.
	exposedRows keysAndValuesDo: [ :rowIndex :morph |
		self transformRow: morph index: rowIndex ]
]

{ #category : 'accessing' }
RiFTTableContainer >> valuableForMouseEnter [
	^ valuableForMouseEnter
]

{ #category : 'accessing' }
RiFTTableContainer >> valuableForMouseLeave [
	^ valuableForMouseLeave
]
