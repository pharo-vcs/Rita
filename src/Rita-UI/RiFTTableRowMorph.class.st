"
I am a row of a `RiFTTableContainer`, which tells when the mouse enters or leaves it.

## Implementation Notes

The container changes the class of existing rows to mine, which requires the same instance variables as `FTTableRowMorph`. This is why I keep what to evaluate in morph properties: do not add instance variables to me.
"
Class {
	#name : 'RiFTTableRowMorph',
	#superclass : 'FTTableRowMorph',
	#category : 'Rita-UI-FastTable',
	#package : 'Rita-UI',
	#tag : 'FastTable'
}

{ #category : 'event handling' }
RiFTTableRowMorph >> mouseEnter: evt [
	self valueOfProperty: #ritaMouseEnter ifPresentDo: [ :valuable | valuable value ].
	^ super mouseEnter: evt.
	
]

{ #category : 'event handling' }
RiFTTableRowMorph >> mouseLeave: evt [
	self valueOfProperty: #ritaMouseLeave ifPresentDo: [ :valuable | valuable value ].
	^ super mouseLeave: evt.
	
]

{ #category : 'event handling' }
RiFTTableRowMorph >> valuableForMouseEnter: aValuable [
	self setProperty: #ritaMouseEnter toValue: aValuable
]

{ #category : 'event handling' }
RiFTTableRowMorph >> valuableForMouseLeave: aValuable [
	self setProperty: #ritaMouseLeave toValue: aValuable
]
