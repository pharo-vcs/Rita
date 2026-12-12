"
I tell `RiTorchRenderer` whether the shapes it builds react to the mouse. They do unless my value is false.

The renderer sets me to false while it builds the contents of a popup: it builds them with the same methods as the canvas, but the shapes of a popup must not select nodes, nor be indexed by the `RiHighlightingController` in place of those of the canvas.
"
Class {
	#name : 'RiShouldAddInteractions',
	#superclass : 'DynamicVariable',
	#category : 'Rita-Roassal3-Interactions',
	#package : 'Rita-Roassal3',
	#tag : 'Interactions'
}
