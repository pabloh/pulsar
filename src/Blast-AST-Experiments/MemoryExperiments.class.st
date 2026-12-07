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

	self allCompiledMethodsDo: [ :aMethod |
		aBlock value: aMethod.
		aMethod allBlocksDo: aBlock.	
	]
]

{ #category : 'classes and traits' }
MemoryExperiments class >> allCompiledMethodsDo: aBlock [
	"CompiledMethod allInstancesDo: aBlock would include not installed methods"

	self allClassesTraitsAndMetaClasesDo: [ :aBehavior | | packageName | 
		packageName := aBehavior package name.
		"Skip methods from Blast/Pulsar"
		((packageName beginsWith: 'Blast') or: [ packageName beginsWith: 'Pulsar' ]) ifFalse: [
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
MemoryExperiments class >> literalSizeInMemory: aLiteral visited: visited [
	| total |

 	(visited includes: aLiteral) ifTrue: [ ^ 0 ].
	"(aLiteral isLiteral not and: [(aLiteral isKindOf: BlockClosure) not] ) ifTrue: [ self break ]."
  	 visited add: aLiteral.

   	 total := aLiteral sizeInMemory.

    	aLiteral isArray ifTrue: [
     		aLiteral do: [ :each |
            		total := total + (self literalSizeInMemory: each visited: visited)
		]
	].

	(aLiteral isKindOf: ScaledDecimal) ifTrue: [
 	       total := total
  	          + (self literalSizeInMemory: aLiteral numerator visited: visited)
   	          + (self literalSizeInMemory: aLiteral denominator visited: visited)
    	          + (self literalSizeInMemory: aLiteral scale visited: visited)
    	].

    	^ total
]
