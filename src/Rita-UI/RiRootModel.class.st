"
I'm a view model for the main (root) repositories browser.

## Variables

### Instance variables

- **repositories** (`Collection of RiRepository`): the repositories to list, those of all the backends.
- **connectHierarchies** (`Boolean`): whether the canvas draws lines between the classes and their superclass. A button of the canvas changes it.
- **actionsAnnouncer** (`Announcer`): announces the actions of the user.
- **showLegend** (`Boolean`): whether the legend of the canvas is unfolded. I keep it so that it survives the rebuilds of the canvas.
"
Class {
	#name : 'RiRootModel',
	#superclass : 'Object',
	#instVars : [
		'repositories',
		'connectHierarchies',
		'actionsAnnouncer',
		'showLegend'
	],
	#category : 'Rita-UI-Models',
	#package : 'Rita-UI',
	#tag : 'Models'
}

{ #category : 'instance creation' }
RiRootModel class >> newWithAvailableRepositories [

	^ self new
		  repositories: RiRepository availableRepositories;
		  yourself
]

{ #category : 'accessing' }
RiRootModel >> actionsAnnouncer [
	^ actionsAnnouncer
]

{ #category : 'accessing' }
RiRootModel >> announceAction: aSymbol iceNode: iceNode [

	iceNode ifNil: [ ^self ].

	actionsAnnouncer announce: 
		(RiActionAnnouncement new
			 kind: aSymbol;
			 data: iceNode key asString;
			 yourself)

]

{ #category : 'accessing' }
RiRootModel >> connectHierarchies [
	^ connectHierarchies
]

{ #category : 'accessing' }
RiRootModel >> connectHierarchies: anObject [
	connectHierarchies := anObject
]

{ #category : 'initialization' }
RiRootModel >> initialize [

	super initialize.
	connectHierarchies := true.
	showLegend := false.
	actionsAnnouncer := Announcer new
]

{ #category : 'accessing' }
RiRootModel >> repositories [
	^ repositories
]

{ #category : 'accessing' }
RiRootModel >> repositories: aCollection [ 
	repositories := aCollection
]

{ #category : 'accessing' }
RiRootModel >> showLegend [
	"Answer whether the legend of the diff canvas is unfolded."

	^ showLegend
]

{ #category : 'accessing' }
RiRootModel >> showLegend: aBoolean [

	showLegend := aBoolean
]

{ #category : 'accessing' }
RiRootModel >> toggle: aSymbol [

	self perform: aSymbol asMutator with: (self perform: aSymbol) not
]
