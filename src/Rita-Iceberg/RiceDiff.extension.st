Extension { #name : 'RiceDiff' }

{ #category : '*Rita-Iceberg' }
RiceDiff >> buildForAllFiles [

	| files changes |
	files := (source fileSystem childNames, target fileSystem childNames) asSet.
	changes := files collect: [ :each | IceGitChange on: each ].
	
	self buildForChanges: changes
]

{ #category : '*Rita-Iceberg' }
RiceDiff >> buildShowingUnchanged: aRiUnchangedEntitiesScope [
	"Build me like #build, with the entities without changes aRiUnchangedEntitiesScope chooses in my tree."

	self buildForChanges: ((RiUntouchedPackagesReader diff: self) changesShowing: aRiUnchangedEntitiesScope from: (source changesTo: target) asArray).
	self diffTree: (aRiUnchangedEntitiesScope selectFrom: mergedTree)
]
