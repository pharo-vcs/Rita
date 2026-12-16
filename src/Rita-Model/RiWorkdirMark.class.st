"
I mark what is in the working directory of the repository: its HEAD commit, or a `RiUncommitedWorkingCopy` when files were modified since.

I can be on another element than the `RiImageMark`, when the image and the files on disk do not have the same version of the code.
"
Class {
	#name : 'RiWorkdirMark',
	#superclass : 'RiMark',
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}

{ #category : 'visiting' }
RiWorkdirMark >> accept: aVisitor [
	^ aVisitor visitWorkdirMark: self
]

{ #category : 'accessing' }
RiWorkdirMark >> description [
	^ 'Workdir mark'
]

{ #category : 'testing' }
RiWorkdirMark >> isCurrentVersionMark [

	^ true
]
