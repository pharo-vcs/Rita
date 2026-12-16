"
I am the dialog to search the commits of a repository. I show one empty field per filter of a `RiCommitSearch`, and the commits found must match all the filled fields.

## Life cycle

1. `RiRepositoryCommitsPresenter>>#actionSearch` instantiates me and opens me as a modal dialog.
2. When the user confirms, `RiRepositoryCommitsPresenter>>#actionSearch` asks me `checkIfInvalid:` to refuse a search without any filled field.
3. It then asks me for the search with `search` and runs it with `RiRepositoryCommitsPresenter>>#searchCommits:`.

## Usage

I have no model. I do not run the search: I only build the `RiCommitSearch`.

## Variables

### Instance variables

- **commitIdInput** (`SpTextInputFieldPresenter`): the input of the commit id.
- **messageInput** (`SpTextInputFieldPresenter`): the input of the commit message.
- **authorInput** (`SpTextInputFieldPresenter`): the input of the author.
- **fileNameInput** (`SpTextInputFieldPresenter`): the input of the changed file.
- **packageInput** (`SpTextInputFieldPresenter`): the input of the changed package.
- **classInput** (`SpTextInputFieldPresenter`): the input of the changed class.
- **methodInput** (`SpTextInputFieldPresenter`): the input of the changed method.
- **explanationLabel** (`SpLabelPresenter`): explains how the filters combine.
"
Class {
	#name : 'RiRepositorySearchPresenter',
	#superclass : 'RiPresenter',
	#instVars : [
		'commitIdInput',
		'messageInput',
		'authorInput',
		'fileNameInput',
		'packageInput',
		'classInput',
		'methodInput',
		'explanationLabel'
	],
	#category : 'Rita-UI-Spec-Search',
	#package : 'Rita-UI',
	#tag : 'Spec-Search'
}

{ #category : 'accessing' }
RiRepositorySearchPresenter class >> defaultPreferredExtent [

	^ 540 @ 420
]

{ #category : 'accessing' }
RiRepositorySearchPresenter >> checkIfInvalid: aBlockClosure [
	"Evaluate aBlockClosure with the reason when my search has no filled field."

	self search ifEmpty: [ aBlockClosure value: 'Fill at least one field to search commits.' ]
]

{ #category : 'layout' }
RiRepositorySearchPresenter >> defaultLayout [

	| grid fields |
	fields := {
		          ('Commit id' -> #commitIdInput).
		          ('Message' -> #messageInput).
		          ('Author' -> #authorInput).
		          ('File' -> #fileNameInput).
		          ('Package' -> #packageInput).
		          ('Class' -> #classInput).
		          ('Method' -> #methodInput) }.

	grid := SpGridLayout new
		        beColumnNotHomogeneous;
		        beRowNotHomogeneous;
		        rowSpacing: 4;
		        columnSpacing: 8;
		        column: 2 expand: true;
		        yourself.

	fields withIndexDo: [ :each :row |
		grid
			add: each key atPoint: 1 @ row;
			add: each value atPoint: 2 @ row;
			row: row expand: false ].

	^ SpBoxLayout newTopToBottom
		  add: explanationLabel expand: false;
		  add: grid expand: false;
		  yourself
]

{ #category : 'initialization' }
RiRepositorySearchPresenter >> initializeDialogWindow: aDialogWindowPresenter [

	aDialogWindowPresenter
		addButton: 'Cancel' do: [ :presenter |
			presenter triggerCancelAction.
			presenter close ];
		addDefaultButton: 'Search' do: [ :presenter |
			presenter triggerOkAction.
			presenter beOk.
			presenter close ]
]

{ #category : 'initialization' }
RiRepositorySearchPresenter >> initializePresenters [

	commitIdInput := self newTextInput
		                 placeholder: 'Part of the id of the commit';
		                 yourself.
	messageInput := self newTextInput
		                placeholder: 'Part of the message of the commit';
		                yourself.
	authorInput := self newTextInput
		               placeholder: 'Part of the name or of the email of the author';
		               yourself.
	fileNameInput := self newTextInput
		                 placeholder: 'Part of the path of a file changed by the commit';
		                 yourself.
	packageInput := self newTextInput
		                placeholder: 'Part of the name of a package changed by the commit';
		                yourself.
	classInput := self newTextInput
		              placeholder: 'Part of the name of a class or trait changed by the commit';
		              yourself.
	methodInput := self newTextInput
		               placeholder: 'Part of the selector of a method changed by the commit';
		               yourself.
	explanationLabel := self newLabel
		                    label: 'Alone, the method filter matches the methods of every class. With a class or a package, only the methods of this class or package match.

The search selects the first matching commit. Use the up and down arrows of the commit list to navigate the results, and the little cross to cancel the search.';
		                    wrap: true;
		                    yourself.

	self focusOrder
		add: commitIdInput;
		add: messageInput;
		add: authorInput;
		add: fileNameInput;
		add: packageInput;
		add: classInput;
		add: methodInput
]

{ #category : 'accessing' }
RiRepositorySearchPresenter >> search [
	"Answer the RiCommitSearch described by my fields."

	^ RiCommitSearch new
		  commitId: commitIdInput text;
		  message: messageInput text;
		  author: authorInput text;
		  fileName: fileNameInput text;
		  packageName: packageInput text;
		  className: classInput text;
		  methodSelector: methodInput text;
		  yourself
]

{ #category : 'accessing' }
RiRepositorySearchPresenter >> windowTitle [

	^ 'Search commits'
]
