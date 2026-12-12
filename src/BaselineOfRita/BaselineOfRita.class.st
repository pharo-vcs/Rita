"
I load Rita, a tool that shows git changes as pictures next to their text.

I declare no external dependency. Rita uses the Iceberg, Roassal and Spec that are in the image, and loading the full Roassal project is avoided on purpose.
"
Class {
	#name : 'BaselineOfRita',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfRita',
	#package : 'BaselineOfRita'
}

{ #category : 'baselines' }
BaselineOfRita >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'Rita-Model';
			package: 'Rita-Iceberg' with: [ spec requires: #( 'Rita-Model' ) ];
			package: 'Rita-Model-Tests' with: [ spec requires: #( 'Rita-Model' ) ];
			package: 'Rita-Iceberg-Tests' with: [ spec requires: #( 'Rita-Model' 'Rita-Iceberg' ) ];
			package: 'Rita-Roassal3' with: [ spec requires: #( 'Rita-Model' ) ];
			package: 'Rita-UI' with: [ spec requires: #( 'Rita-Model' 'Rita-Iceberg' 'Rita-Roassal3' ) ];
			package: 'Rita-UI-Tests' with: [ spec requires: #( 'Rita-UI' ) ] ]
]
