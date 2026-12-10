"
I declare the settings of Rita, in the group ""Git change visualiser - Rita"" under Tools in the settings browser, and keep those that are not kept elsewhere. The Settings button of the diff toolbar opens the settings browser on this group.

The settings:
- ""Similarity of a renamed class (%)"", kept in `RiceMoveDetector class>>#minimumSimilarityPercentage`;
- ""Untouched elements to show"": which elements without changes a diff shows, a subclass of `RiUnchangedEntitiesScope`, those of the touched packages by default;
- ""Kinds of untouched elements to show"": packages, classes and traits, methods, properties; packages and classes by default.

`#newUnchangedEntitiesScope` answers the scope the diffs of the UI are built with. When a setting changes, my `#announcer` announces a `RiSettingsChanged`, and `RiRepositoryPresenter` builds its diffs again.

Class-side instance variables:
- unchangedEntitiesScopeClass: the chosen subclass of `RiUnchangedEntitiesScope`, or nil for the default.
- untouchedKinds: the kinds of untouched elements to show, among #packages, #classes, #methods and #properties.
- announcer: the announcer of the changes of the settings.
"
Class {
	#name : 'RiSettings',
	#superclass : 'Object',
	#classInstVars : [
		'unchangedEntitiesScopeClass',
		'announcer',
		'untouchedKinds'
	],
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'private' }
RiSettings class >> announceChange [

	self announcer announce: RiSettingsChanged new
]

{ #category : 'accessing' }
RiSettings class >> announcer [

	^ announcer ifNil: [ announcer := Announcer new ]
]

{ #category : 'defaults' }
RiSettings class >> defaultUnchangedEntitiesScopeClass [

	^ RiChangedPackagesScope
]

{ #category : 'accessing' }
RiSettings class >> minimumSimilarityPercentage [

	^ RiceMoveDetector minimumSimilarityPercentage
]

{ #category : 'accessing' }
RiSettings class >> minimumSimilarityPercentage: anInteger [

	RiceMoveDetector minimumSimilarityPercentage: anInteger.
	self announceChange
]

{ #category : 'accessing' }
RiSettings class >> newUnchangedEntitiesScope [
	"Answer the scope the diffs of the UI are built with."

	^ self unchangedEntitiesScopeClass new
		  kinds: self untouchedKinds;
		  yourself
]

{ #category : 'settings' }
RiSettings class >> settingsOn: aBuilder [

	<systemsettings>
	(aBuilder group: #rita)
		label: 'Git change visualiser - Rita';
		parentName: #tools;
		description: 'Settings of Rita, which shows the changes of git commits as pictures';
		with: [
			(aBuilder pickOne: #unchangedEntitiesScopeClass)
				target: self;
				label: 'Untouched elements to show';
				description:
					'Which elements without changes a diff shows next to the changes, as small empty boxes, to see what the changes touch. The hierarchy and the whole repository read every package of the repository, which is slow on large ones.';
				defaultValue: self defaultUnchangedEntitiesScopeClass;
				domainValues: (RiUnchangedEntitiesScope choices collect: [ :each | each label -> each ]);
				order: 2.
			(aBuilder group: #ritaUntouchedKinds)
				label: 'Kinds of untouched elements to show';
				description: 'The kinds of elements without changes the setting above shows.';
				order: 3;
				with: [
					(aBuilder setting: #showsUntouchedPackages)
						target: self;
						label: 'Packages';
						description: 'Show the packages without changes. Without them, nothing inside them is shown either.';
						defaultValue: true;
						order: 1.
					(aBuilder setting: #showsUntouchedClasses)
						target: self;
						label: 'Classes and traits';
						description: 'Show the classes, traits and extensions without changes.';
						defaultValue: true;
						order: 2.
					(aBuilder setting: #showsUntouchedMethods)
						target: self;
						label: 'Methods';
						description: 'Show the methods without changes of a changed class.';
						defaultValue: false;
						order: 3.
					(aBuilder setting: #showsUntouchedProperties)
						target: self;
						label: 'Properties';
						description: 'Show the properties without changes of a changed class, such as its superclass or its comment, and its variables.';
						defaultValue: false;
						order: 4 ].
			(aBuilder range: #minimumSimilarityPercentage)
				target: self;
				label: 'Similarity of a renamed class (%)';
				description:
					'A class removed and a class added are shown as one class renamed when at least this percentage of their methods and variables are the same. Methods, variables and files are renamed only when their contents are the same.';
				defaultValue: RiceMoveDetector defaultMinimumSimilarityPercentage;
				range: (0 to: 100 by: 5);
				order: 1 ]
]

{ #category : 'private' }
RiSettings class >> showsUntouched: aKind [

	^ self untouchedKinds includes: aKind
]

{ #category : 'private' }
RiSettings class >> showsUntouched: aKind when: aBoolean [

	aBoolean ifTrue: [ self untouchedKinds add: aKind ] ifFalse: [ self untouchedKinds remove: aKind ifAbsent: [ ] ].
	self announceChange
]

{ #category : 'accessing' }
RiSettings class >> showsUntouchedClasses [

	^ self showsUntouched: #classes
]

{ #category : 'accessing' }
RiSettings class >> showsUntouchedClasses: aBoolean [

	self showsUntouched: #classes when: aBoolean
]

{ #category : 'accessing' }
RiSettings class >> showsUntouchedMethods [

	^ self showsUntouched: #methods
]

{ #category : 'accessing' }
RiSettings class >> showsUntouchedMethods: aBoolean [

	self showsUntouched: #methods when: aBoolean
]

{ #category : 'accessing' }
RiSettings class >> showsUntouchedPackages [

	^ self showsUntouched: #packages
]

{ #category : 'accessing' }
RiSettings class >> showsUntouchedPackages: aBoolean [

	self showsUntouched: #packages when: aBoolean
]

{ #category : 'accessing' }
RiSettings class >> showsUntouchedProperties [

	^ self showsUntouched: #properties
]

{ #category : 'accessing' }
RiSettings class >> showsUntouchedProperties: aBoolean [

	self showsUntouched: #properties when: aBoolean
]

{ #category : 'accessing' }
RiSettings class >> unchangedEntitiesScopeClass [

	^ unchangedEntitiesScopeClass ifNil: [ self defaultUnchangedEntitiesScopeClass ]
]

{ #category : 'accessing' }
RiSettings class >> unchangedEntitiesScopeClass: aClass [

	unchangedEntitiesScopeClass := aClass.
	self announceChange
]

{ #category : 'accessing' }
RiSettings class >> untouchedKinds [
	"Answer the kinds of untouched elements to show, among #packages, #classes, #methods and #properties."

	^ untouchedKinds ifNil: [ untouchedKinds := Set withAll: RiUnchangedEntitiesScope defaultKinds ]
]
