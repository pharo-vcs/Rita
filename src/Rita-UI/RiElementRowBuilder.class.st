"
I'm responsible of building the image (a Morph) to show in the comment column of RiRepositoryPresenter.

The graph of the commits can be long to compute, so I do it in the background while the table draws its rows. I keep a graph only once it is complete, and only if it is the one of the last elements I was given: until then my rows have no graph.

## Variables

### Instance variables

- **repositoryPresenter** (`RiRepositoryCommitsPresenter`): the presenter whose table shows my rows.
- **elements** (`Collection of RiElement`): the last elements I was asked to show the graph of.
- **hiedraColumnController** (`HiColumnController`): the complete graph of my elements, or nil while it is computed.

"
Class {
	#name : 'RiElementRowBuilder',
	#superclass : 'Object',
	#instVars : [
		'repositoryPresenter',
		'hiedraColumnController',
		'elements'
	],
	#category : 'Rita-UI-Support',
	#package : 'Rita-UI',
	#tag : 'Support'
}

{ #category : 'instance creation' }
RiElementRowBuilder class >> newForRepositoryPresenter: aRiRepositoryPresenter [
	^ self basicNew
		initializeForRepositoryPresenter: aRiRepositoryPresenter;
		yourself
]

{ #category : 'accessing' }
RiElementRowBuilder >> hiedraMorphAt: item [

	^ (hiedraColumnController isNotNil and: [ hiedraColumnController ruler valueIndices includesKey: item ]) ifTrue: [ hiedraColumnController cellMorphAtValue: item ] ifFalse: [ Morph new ]
]

{ #category : 'mark morph building' }
RiElementRowBuilder >> iconForBranch [
	^ self iconNamed: #branch
]

{ #category : 'mark morph building' }
RiElementRowBuilder >> iconForTag [
	^ (self iconNamed: #breakpoint)
		flipBy: #horizontal
		centerAt: 0 @ 0
]

{ #category : 'mark morph building' }
RiElementRowBuilder >> iconForWorkingCopy [
	^ self iconNamed: #smallSave
]

{ #category : 'initialization' }
RiElementRowBuilder >> initializeForRepositoryPresenter: aRiRepositoryPresenter [

	self initialize.

	repositoryPresenter := aRiRepositoryPresenter
]

{ #category : 'mark morph building' }
RiElementRowBuilder >> localMarkMorphText: text icon: icon [

	^ (self markMorphText: text icon: icon)
		borderStyle: (DashedBorderStyle new
			width: 1;
			dashColors: { self markMorphBorderColor. Color transparent }
				dashLengths: #(2 2);
			yourself);
		yourself
]

{ #category : 'mark morph building' }
RiElementRowBuilder >> markMorphBorderColor [
	self flag: #todo. "Fix... use aesthetics"
	^ self theme textColor alpha: 0.25
]

{ #category : 'mark morph building' }
RiElementRowBuilder >> markMorphText: text icon: icon [
	^ Morph new
		layoutInset: 2 @ 0;
		changeTableLayout;
		listDirection: #leftToRight;
		hResizing: #shrinkWrap;
		vResizing: #shrinkWrap;
		addMorphBack: (icon darker: 1) asMorph;
		addMorphBack: (' ' , text) asMorph;
		color: Color transparent;
		yourself
]

{ #category : 'accessing' }
RiElementRowBuilder >> markMorphsAt: aRiElement [
	^ aRiElement marks collect: [ :each | each accept: self ]
]

{ #category : 'accessing' }
RiElementRowBuilder >> morphAt: item [

	| row |
	row := RiRowMorph new.

	{
		(self hiedraMorphAt: item).
		'   ' asMorph } , (self pinMorphsFor: item) , (self markMorphsAt: item) do: [ :each | row addItemLeft: each ].

	"We need a fixed size for the row so that Spec does not add margins"
	row extent: row minExtent x @ RiSpMorphicConfiguration commitsRowHeight.

	^ row
]

{ #category : 'refreshing' }
RiElementRowBuilder >> newHiedraControllerFor: aCollectionOfRiElement [
	"Answer the complete graph of aCollectionOfRiElement, without arrows. I run in the background: I must not change my builder, whose rows can be drawn at the same time."

	| elementsSet controller |
	elementsSet := aCollectionOfRiElement asIdentitySet.

	controller := HiColumnController new.
	controller renderer
		rowHeight: RiSpMorphicConfiguration commitsRowHeight;
		nodeRadius: 2;
		nodeBorderWidth: 3.0;
		arrowSize: 0;
		cellWidth: 15.

	self setMultipleColorsTo: controller renderer.

	"Create a new ruler model with current table elements"
	controller ruler: (HiRulerBuilder newRulerValues: aCollectionOfRiElement linksBlock: [ :each | each ancestors select: [ :ancestor | elementsSet includes: ancestor ] ]).

	^ controller
]

{ #category : 'accessing' }
RiElementRowBuilder >> pinMorphsFor: aRiElement [
	(repositoryPresenter isPinned: aRiElement)
		ifFalse: [ ^ #() ].
	^ {(self iconNamed: #breakpoint) asMorph}
]

{ #category : 'refreshing' }
RiElementRowBuilder >> refresh [

	self refreshForElements: repositoryPresenter riRepository elements
]

{ #category : 'refreshing' }
RiElementRowBuilder >> refreshForElements: aCollectionOfRiElement [

	elements := aCollectionOfRiElement.
	hiedraColumnController := nil.
	[ self newHiedraControllerFor: aCollectionOfRiElement ] future
		onSuccessDo: [ :controller | self showHiedraController: controller forElements: aCollectionOfRiElement ];
		onFailureDo: [ :error | repositoryPresenter reportWarning: error ]
]

{ #category : 'mark morph building' }
RiElementRowBuilder >> remoteMarkMorphText: text icon: icon [

	^ (self markMorphText: text icon: icon)
		borderStyle: (SimpleBorderStyle new
			width: 1;
			color: self markMorphBorderColor;
			yourself);
		yourself
]

{ #category : 'refreshing' }
RiElementRowBuilder >> setMultipleColorsTo: aHiRenderer [

	aHiRenderer useWheelColorStrategy.
	aHiRenderer colorStrategy colorWheel: ((Color wheel: 5 saturation: 0.45 brightness: 0.95) collect: [ :each | each mixed: 0.75 with: Smalltalk ui theme textColor ])
]

{ #category : 'refreshing' }
RiElementRowBuilder >> showHiedraController: aHiColumnController forElements: aCollectionOfRiElement [
	"Show a graph that was computed in the background, unless I was given other elements in the meantime."

	elements == aCollectionOfRiElement ifFalse: [ ^ self ].
	hiedraColumnController := aHiColumnController.
	repositoryPresenter refreshOnAvatarsUpdate
]

{ #category : 'accessing' }
RiElementRowBuilder >> textColorFor: item [
	^ (repositoryPresenter hasSearchResults not or: [
		repositoryPresenter searchResultIncudes: item ])
			ifTrue: [ self theme textColor ]
			ifFalse: [ self theme disabledColor ]

]

{ #category : 'accessing' }
RiElementRowBuilder >> theme [
	^ Smalltalk ui theme
]

{ #category : 'visiting' }
RiElementRowBuilder >> visitBranchMark: aRiBranchMark [
	^ aRiBranchMark isOnlyLocal
		ifTrue: [
			self
				localMarkMorphText: aRiBranchMark shortname
				icon: self iconForBranch ]
		ifFalse: [
			self
				remoteMarkMorphText: aRiBranchMark shortname
				icon: self iconForBranch ]
]

{ #category : 'visiting' }
RiElementRowBuilder >> visitImageMark: aRiMark [
	^ self
		localMarkMorphText: 'IMAGE'
		icon: self iconForWorkingCopy
]

{ #category : 'visiting' }
RiElementRowBuilder >> visitTagMark: aRiTagMark [
	^ self
		remoteMarkMorphText: aRiTagMark name
		icon: self iconForTag
]

{ #category : 'visiting' }
RiElementRowBuilder >> visitWorkdirMark: aRiMark [
	^ self
		localMarkMorphText: 'WORKDIR'
		icon: self iconForWorkingCopy
]
