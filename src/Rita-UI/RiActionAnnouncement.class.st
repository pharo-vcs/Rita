"
I announce what the user did on a node of a diff, so that a tool can record how Rita is used. `RiRootModel>>#announceAction:iceNode:` announces me on `RiRootModel>>#actionsAnnouncer`. Nothing in Rita listens to me.

## Variables

### Instance variables

- **timestamp** (`Float`): the time of the action, in seconds since midnight.
- **kind** (`Symbol`): the action: `#select` for a selected node, `#torchPopup` for the popup of an unfolded node.
- **data** (`String`): the key of the node.
"
Class {
	#name : 'RiActionAnnouncement',
	#superclass : 'Announcement',
	#instVars : [
		'timestamp',
		'kind',
		'data'
	],
	#category : 'Rita-UI-Support',
	#package : 'Rita-UI',
	#tag : 'Support'
}

{ #category : 'converting' }
RiActionAnnouncement >> asOrderedDictionary [
	"Convert to a dictionary which is convenient to be written as JSON."

	^ {
		#secondsSinceMidnight -> timestamp.
		#kind -> kind.
		#description -> data.
	} asOrderedDictionary

]

{ #category : 'accessing' }
RiActionAnnouncement >> currentTimestamp [
	"Number of seconds since midnight, as Float with decimals."

	^ DateAndTime now asDuration asMilliSeconds / 1000.0
]

{ #category : 'accessing' }
RiActionAnnouncement >> data [
	^ data
]

{ #category : 'accessing' }
RiActionAnnouncement >> data: anObject [
	data := anObject
]

{ #category : 'initialization' }
RiActionAnnouncement >> initialize [ 
	super initialize.
	
	timestamp := self currentTimestamp
]

{ #category : 'accessing' }
RiActionAnnouncement >> kind [
	^ kind
]

{ #category : 'accessing' }
RiActionAnnouncement >> kind: anObject [
	kind := anObject
]

{ #category : 'accessing' }
RiActionAnnouncement >> timestamp [
	^ timestamp
]

{ #category : 'accessing' }
RiActionAnnouncement >> timestamp: anObject [
	timestamp := anObject
]
