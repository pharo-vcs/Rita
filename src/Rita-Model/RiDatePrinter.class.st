"
I'm a personalized human-readable printer for Date.

## Variables

### Instance variables

- **extendedDatePrinter** (`ExtendedDatePrinter`): prints the date, in the format I give it.
"
Class {
	#name : 'RiDatePrinter',
	#superclass : 'Object',
	#instVars : [
		'extendedDatePrinter'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'initialization' }
RiDatePrinter >> initialize [
	super initialize.
	extendedDatePrinter := ExtendedDatePrinter new
]

{ #category : 'printing' }
RiDatePrinter >> printDate: aDate on: stream [
	extendedDatePrinter
		printDate: aDate
		format: #(1 2 3 $  2 2 1)
		on: stream
]

{ #category : 'printing' }
RiDatePrinter >> stringFor: aDate [
	^ String streamContents: [ :stream |
		self printDate: aDate on: stream ]
]
