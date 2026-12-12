"
I visit a `RiceDefinition` and answer the selector that builds the contents of its popup on the canvas. `RiTorchRenderer>>#popupForCollapsedNode` performs this selector on itself, with the node as argument.

An entity with contents, such as a package or a class, shows its shape unfolded. The others show their text diff.

A new kind of definition needs a method here and in `RiIceDefinitionIconVisitor`.

## Variables

### Instance variables

- **renderer** (`Object`): not used.
"
Class {
	#name : 'RiDetailedPopupHackyVisitor',
	#superclass : 'Object',
	#instVars : [
		'renderer'
	],
	#category : 'Rita-Roassal3-Rendering',
	#package : 'Rita-Roassal3',
	#tag : 'Rendering'
}

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitClassDefinition: anIceClassDefinition [

	^ #shapeForClassInExpandedMode:
]

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitDirectoryDefinition: d [

	^ #popupDiffMorphFor:
]

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitExtensionDefinition: anIceExtensionDefinition [

	^ #shapeForClassInExpandedMode:
]

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitFileNode: anIceFileDefinition [

	^ #popupDiffMorphFor:
]

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitMethodNode: anIceMethodDefinition [

	^ #popupDiffMorphFor:
]

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitPackage: anIcePackageDefinition [

	^ #shapeForContentsOfCollapsedPackage:
]

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitPropertyDefinition: anIcePropertyDefinition [

	^ #popupDiffMorphFor:
]

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitTraitDefinition: anIceTraitDefinition [

	^ #shapeForClassInExpandedMode:
]

{ #category : 'visiting' }
RiDetailedPopupHackyVisitor >> visitVariableDefinition: anIceVariableDefinition [

	^ #popupDiffMorphFor:
]
