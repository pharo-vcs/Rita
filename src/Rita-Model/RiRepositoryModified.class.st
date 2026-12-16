"
I am announced by the `#announcer` of a `RiRepository` when its backend tells that the repository was modified, for example by a change of code in the image or by a commit. The elements of the repository are not updated yet: the page that shows them sends `RiRepository>>#refreshUncommittedElements`.
"
Class {
	#name : 'RiRepositoryModified',
	#superclass : 'Announcement',
	#category : 'Rita-Model-Core',
	#package : 'Rita-Model',
	#tag : 'Core'
}
