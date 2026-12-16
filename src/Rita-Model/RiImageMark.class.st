"
I mark what is loaded in the image: the commit its packages come from, or a `RiUncommitedWorkingCopy` when they were modified since. A repository without loaded package has no such mark.

I can be on another element than the `RiWorkdirMark`, when the image and the files on disk do not have the same version of the code.
"
Class {
	#name : 'RiImageMark',
	#superclass : 'RiMark',
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'visiting' }
RiImageMark >> accept: aVisitor [
	^ aVisitor visitImageMark: self
]

{ #category : 'accessing' }
RiImageMark >> description [
	^ 'Image mark'
]

{ #category : 'testing' }
RiImageMark >> isCurrentVersionMark [

	^ true
]
