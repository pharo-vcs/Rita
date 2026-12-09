"
I am an entity that was renamed: a class or a trait, a method, a file. I may have moved too, for example a method renamed while it was pulled up to its superclass: my `#originContainerName` then differs from the name of my new container.

I am a `RiceMove` that visitors and users tell apart, because a new name says more about a change than a new place.
"
Class {
	#name : 'RiceRename',
	#superclass : 'RiceMove',
	#category : 'Rita-Model-Changes',
	#package : 'Rita-Model',
	#tag : 'Changes'
}

{ #category : 'visiting' }
RiceRename >> accept: aVisitor [

	^ aVisitor visitRename: self
]

{ #category : 'accessing' }
RiceRename >> icon [

	^ self iconNamed: #edit
]

{ #category : 'testing' }
RiceRename >> isRename [

	^ true
]

{ #category : 'printing' }
RiceRename >> moveDescription [
	"Answer my former name, such as 'renamed from #one', and my former container when I moved too."

	^ String streamContents: [ :stream |
		  stream
			  nextPutAll: 'renamed from ';
			  nextPutAll: oldDefinition name.
		  originContainerName = origin destinationContainerName ifFalse: [
			  stream
				  nextPutAll: ' in ';
				  nextPutAll: originContainerName ] ]
]
