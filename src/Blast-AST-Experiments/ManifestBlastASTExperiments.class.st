"
Please describe the package using the class comment of the included manifest class. The manifest class also includes other additional metadata for the package. These meta data are used by other tools such as the SmalllintManifestChecker and the critics Browser
"
Class {
	#name : 'ManifestBlastASTExperiments',
	#superclass : 'PackageManifest',
	#category : 'Blast-AST-Experiments-Manifest',
	#package : 'Blast-AST-Experiments',
	#tag : 'Manifest'
}

{ #category : 'code-critics' }
ManifestBlastASTExperiments class >> ruleBadMessageRule2V1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'AstMemoryExperiments class' #allCompiledMethodsSizeInMemory #true)) #'2026-11-27T10:29:33.925723-03:00') #(#(#RGMethodDefinition #(#'AstMemoryExperiments class' #recursiveSizeInMemory:visited: #true)) #'2026-12-02T16:02:01.038571-03:00') #(#(#RGMethodDefinition #(#'AstMemoryExperiments class' #allCompiledMethodsLiteralsAndReferencesSizeInMemory #true)) #'2026-12-06T17:56:05.712522-03:00') )
]

{ #category : 'code-critics' }
ManifestBlastASTExperiments class >> ruleLongMethodsRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'AstMemoryExperiments class' #allCompiledMethodsSizeInMemory #true)) #'2026-11-27T15:23:00.158248-03:00') )
]

{ #category : 'code-critics' }
ManifestBlastASTExperiments class >> ruleReCyclomaticComplexityRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'AstMemoryExperiments class' #allCompiledMethodsSizeInMemory #true)) #'2026-11-27T10:29:36.512759-03:00') )
]

{ #category : 'code-critics' }
ManifestBlastASTExperiments class >> ruleSelfSentNotImplementedRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'AstMemoryExperiments class' #allCompiledMethodsLiteralsSizeInMemory #true)) #'2026-12-01T19:00:20.992229-03:00') )
]

{ #category : 'code-critics' }
ManifestBlastASTExperiments class >> ruleUncommonMessageSendRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'AstMemoryExperiments class' #allCompiledMethodsLiteralsSizeInMemory #true)) #'2026-12-01T19:38:47.015594-03:00') )
]
