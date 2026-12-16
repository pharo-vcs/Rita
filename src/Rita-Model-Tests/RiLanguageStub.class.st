"
I am the language of the methods of `RiMoveDetectorTest`. I recognize a renamed method without any parser: its body is what follows the first caret of its source.
"
Class {
	#name : 'RiLanguageStub',
	#superclass : 'RiLanguage',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'comparing' }
RiLanguageStub >> bodyKeyOf: aMethodDefinition [

	^ aMethodDefinition sourceCode copyAfter: $^
]
