"
I answer what depends on the programming language of a definition, so that the diff model knows no language: whether a method is a test, whether a change has a low impact, how to recognize a renamed method, and how to find the entity in the current image.

I am the language of the definitions whose backend gives none. My answers hold for any language: nothing is a test, only a change of comment has a low impact, no method is recognized as renamed, and nothing can be browsed.

To support a language, make a subclass of me in the backend and give an instance of it to the definitions with `RiDefinition>>#language:`. Override only the methods whose answer is different in this language. One instance is enough for a whole diff, since I have no state.
"
Class {
	#name : 'RiLanguage',
	#superclass : 'Object',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'comparing' }
RiLanguage >> bodyKeyOf: aMethodDefinition [
	"Answer what a method keeps when it is only renamed, such as its body, to compare it with the one of another method. Answer nil when it cannot tell: the method is then never shown as renamed."

	^ nil
]

{ #category : 'image' }
RiLanguage >> classInImageNamed: aString [
	"Answer the class or the trait of the current image with this name, or nil when there is none."

	^ nil
]

{ #category : 'accessing' }
RiLanguage >> commentPropertyNames [
	"Answer the names of the properties that only document their owner. A class where only these changed has a low impact change."

	^ #( comment )
]

{ #category : 'testing' }
RiLanguage >> isDefaultValue: aValue ofPropertyNamed: aPropertyName [
	"Answer whether aValue says nothing about its owner, so that the property is not shown."

	^ aValue isNil
]

{ #category : 'comparing' }
RiLanguage >> isLowImpactChangeFrom: anOldMethodDefinition to: aNewMethodDefinition [
	"Answer whether the two versions of a method behave the same."

	^ anOldMethodDefinition sourceCode = aNewMethodDefinition sourceCode
]

{ #category : 'testing' }
RiLanguage >> isUnitTest: aMethodDefinition [
	"Answer whether aMethodDefinition is a test."

	^ false
]

{ #category : 'accessing' }
RiLanguage >> lowImpactPropertyNames [
	"Answer the names of the properties whose change does not affect the behavior of the code."

	^ self commentPropertyNames
]

{ #category : 'image' }
RiLanguage >> methodInImageFor: aMethodDefinition [
	"Answer the method of the current image with the class and the name of aMethodDefinition, or nil when there is none."

	^ nil
]

{ #category : 'image' }
RiLanguage >> packageInImageNamed: aString [
	"Answer the package of the current image with this name, or nil when there is none."

	^ nil
]
