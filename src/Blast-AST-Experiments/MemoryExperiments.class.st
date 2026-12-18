Class {
	#name : 'MemoryExperiments',
	#superclass : 'Object',
	#category : 'Blast-AST-Experiments',
	#package : 'Blast-AST-Experiments'
}

{ #category : 'classes and traits' }
MemoryExperiments class >> allClassesTraitsAndMetaClasesDo: aBlock [

	^ Smalltalk globals allBehaviorsDo: aBlock 
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allClassesTraitsAndMetaClasses [
	"There is no similar method at RBBrowserEnvironment 
		(also RBBrowserEnvironment>>allMetaClasses seems to be broken)"

	^ Smalltalk globals allBehaviors
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allCompiledMethods [
	|res|
	res := OrderedCollection new: self allDefinedMethodsCount .
	self allCompiledMethodsDo: [ :aMethod | res add: aMethod ].
	^ res
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allCompiledMethodsAndBlocksDo: aBlock [

	self allCompiledMethodsDo: [ :aMethod |	aMethod withAllBlocksDo: aBlock ]
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allCompiledMethodsCount [
	|result|
	result := 0.	
	self allCompiledMethodsDo: [ result := result + 1 ].
	^ result
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allCompiledMethodsDo: aBlock [
	"CompiledMethod allInstancesDo: aBlock would include not installed methods"

	"Skip methods from Blast/Pulsar"
	self allClassesTraitsAndMetaClasesDo: [ :aBehavior | | packageName | 
		packageName := aBehavior package name.		
		((packageName beginsWith: 'Blast') or: [ (packageName beginsWith: 'Pulsar') or: 
			[ packageName == #BaselineOfPulsar ] ]) ifFalse: [
			aBehavior methodDictionary do: [ :aMethod | aBlock cull: aMethod ]
		]
	]
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allDefinedMethods [
	|res|
	res := OrderedCollection new: self allDefinedMethodsCount .
	self allDefinedMethodsDo: [ :aMethod | res add: aMethod ].
	^ res
	
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allDefinedMethodsCount [
	|result|
	result := 0.	
	self allDefinedMethodsDo: [ result := result + 1 ].
	^ result
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allDefinedMethodsDo: aBlock [
	self allCompiledMethodsDo: [ :aMethod |
		"Only iterate through installed methods"
		aMethod isFromTrait ifFalse: [ aBlock cull: aMethod ]
	].
]

{ #category : 'helper methods' }
MemoryExperiments class >> recursiveSizeInMemory: aLiteral visited: visited [
	| total |

 	(visited includes: aLiteral) ifTrue: [ ^ 0 ].
	"(aLiteral isLiteral not and: [(aLiteral isKindOf: BlockClosure) not] ) ifTrue: [ self break ]."
  	 visited add: aLiteral.

   	 total := aLiteral sizeInMemory.

    	aLiteral isArray ifTrue: [
     		aLiteral do: [ :each |
            		total := total + (self recursiveSizeInMemory: each visited: visited)
		]
	].

	(aLiteral isKindOf: ScaledDecimal) ifTrue: [
 	       total := total
  	          + (self recursiveSizeInMemory: aLiteral numerator visited: visited)
   	          + (self recursiveSizeInMemory: aLiteral denominator visited: visited)
    	          + (self recursiveSizeInMemory: aLiteral scale visited: visited)
    	].

    	^ total
]

{ #category : 'saving' }
MemoryExperiments class >> saveNothing [
	AstMemoryExperiments saveNothing.
	SourceMemoryExperiments saveNothing 
]
