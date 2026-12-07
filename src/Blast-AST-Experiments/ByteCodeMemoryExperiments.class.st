"
An BytecodeMemoryExperiments is a class for helping profiling bytecode memory footpring.
"
Class {
	#name : 'ByteCodeMemoryExperiments',
	#superclass : 'MemoryExperiments',
	#category : 'Blast-AST-Experiments',
	#package : 'Blast-AST-Experiments'
}

{ #category : 'souce code space' }
ByteCodeMemoryExperiments class >> allCompiledMethodsByteCodeSizeInMemory [
	|res|
	res :=0.
	
	self allCompiledMethodsAndBlocksDo:  [ :aMethod | 
		res := res + (aMethod endPC - aMethod initialPC + 1)  roundUpTo: 8.
	].

	^res
	
]

{ #category : 'souce code space' }
ByteCodeMemoryExperiments class >> allCompiledMethodsLiteralsAndReferencesSizeInMemory [
	|res set|
	res :=0.
	
	set := IdentitySet new.
	
	self allCompiledMethodsAndBlocksDo:  [ :aCompiledCode |
			"Select the references only to proper literals"
			res := res + ((aCompiledCode literals select: #isLiteral) size * Smalltalk vm wordSize).
		
			aCompiledCode literalsDo: [ :aLiteral |
				(aLiteral isKindOf: ConstantBlockClosure) ifTrue: [
					res := res +  (self literalSizeInMemory: (aLiteral literal) visited: set).
					res := res + Smalltalk vm wordSize.
				].
				
				aLiteral isLiteral ifTrue: [
					"If the Literal if not an immediate also store the size of the structe it points to"
					res := res +  (self literalSizeInMemory: aLiteral visited: set)
				].
			 ].
	].
		
	self allCompiledMethodsDo:  [ :aCompiledMethod |
		"Store the selector plus its pointer"
		res := res + Smalltalk vm wordSize.
		res := res + (self literalSizeInMemory: aCompiledMethod selector visited: set).
		
		aCompiledMethod penultimateLiteral isMethodProperties ifTrue: [ |methodProperties|			
			methodProperties := aCompiledMethod penultimateLiteral.
			methodProperties pragmasDo: [ :aPragma |
				"Store the pointers to the arguments and selector"
				res := res + (2 * Smalltalk vm wordSize).				
				
				res := res + (self literalSizeInMemory: aPragma selector visited: set).
				res := res + (self literalSizeInMemory: aPragma arguments visited: set).
			]
		 ]
	].

	^res
]

{ #category : 'souce code space' }
ByteCodeMemoryExperiments class >> allCompiledMethodsLiteralsSizeInMemory [
	|res set|
	res :=0.
	
	set := IdentitySet new.
	
	self allCompiledMethodsAndBlocksDo:  [ :aCompiledCode |
			aCompiledCode literalsDo: [ :aLiteral |
				(aLiteral isKindOf: ConstantBlockClosure) ifTrue: [					
					res := res +  (self literalSizeInMemory: (aLiteral literal) visited: set)									
				].
				
				aLiteral isLiteral ifTrue: [
					"If the Literal if not an immediate store the size of the structe it points to"
					res := res +  (self literalSizeInMemory: aLiteral visited: set)
				].				
			 ].
	].
		
	self allCompiledMethodsDo:  [ :aCompiledMethod |
		res := res + (self literalSizeInMemory: aCompiledMethod selector visited: set).
		
		aCompiledMethod penultimateLiteral isMethodProperties ifTrue: [ |methodProperties|
			methodProperties := aCompiledMethod penultimateLiteral.
			
			methodProperties pragmasDo: [ :aPragma |
				res := res +  (self literalSizeInMemory: aPragma selector visited: set).				
				res := res + (self literalSizeInMemory: aPragma arguments visited: set).				
			]
		 ]
	].

	^res
]

{ #category : 'souce code space' }
ByteCodeMemoryExperiments class >> allCompiledMethodsSizeInMemory [
	|res set|
	res :=0.
	
	set := IdentitySet new.
	
	self allCompiledMethodsAndBlocksDo:  [ :aCompiledCode |
		res := res + aCompiledCode sizeInMemory.
		
		aCompiledCode allLiterals
			reject: [ :aLiteral | aLiteral isCompiledBlock or: [ aLiteral isCompiledMethod or: [ aLiteral isMethodProperties  ] ] ]
			thenDo: [ :aLiteral |
				(aLiteral  isKindOf: Variable) ifTrue: [
					res := res +  (self literalSizeInMemory: (aLiteral name) visited: set)
				].
				(aLiteral isKindOf: ConstantBlockClosure) ifTrue: [
					res := res +  (self literalSizeInMemory: (aLiteral literal) visited: set)
				].
			
				"(aLiteral isLiteral or: [ { Variable. BlockClosure . Association. TFSameThreadRunner. TFExternalFunction. Class . TFDerivedType . ExternalAddress} anySatisfy: [ :klass | aLiteral isKindOf:klass ]) ifTrue: [ "
	
				(aLiteral isLiteral or: [ { Variable. BlockClosure . Association } anySatisfy: [ :klass | aLiteral isKindOf:klass ] ]) ifTrue: [
					res := res +  (self literalSizeInMemory: aLiteral visited: set)			
				].			
			 ].
	].
		
	self allCompiledMethodsDo:  [ :aCompiledMethod |		
		aCompiledMethod penultimateLiteral isMethodProperties ifTrue: [ |methodProperties|
			methodProperties := aCompiledMethod penultimateLiteral.
						
			res := res + methodProperties sizeInMemory .
			(self literalSizeInMemory: methodProperties selector visited: set).
			
			methodProperties pragmasDo: [ :aPragma |
				res := res +  aPragma sizeInMemory.
				res := res +  (self literalSizeInMemory: aPragma selector visited: set).
				res := res +  (self literalSizeInMemory: aPragma arguments visited: set)				
			].
		
			(methodProperties properties associationsSelect: [ :anAssociation|
				#(extensionPackage traitSource) includes: anAssociation key
			]) associationsDo: [ :anAssociation | 
				res := res +  (self literalSizeInMemory: anAssociation key visited: set).
				res := res + anAssociation sizeInMemory.	
				"Dont count the associated Class, Trait or Protocol at the value"
			] .
		].
	].

	^res
]

{ #category : 'souce code space' }
ByteCodeMemoryExperiments class >> allCompiledMethodsVariableNamesSizeInMemory [
	|res set|
	res :=0.
	
	set := IdentitySet new.
	
	self allCompiledMethodsAndBlocksDo:  [ :aCompiledCode |
			aCompiledCode allLiterals do: [ :aLiteral |
				(aLiteral isKindOf: Variable) ifTrue: [
					res := res +  (self literalSizeInMemory: (aLiteral name) visited: set)
				].
			 ].
	].

	^res
]

{ #category : 'souce code space' }
ByteCodeMemoryExperiments class >> allCompiledMethodsVariableSizeInMemory [
	|res set|
	res :=0.
	
	set := IdentitySet new.
	
	self allCompiledMethodsAndBlocksDo:  [ :aCompiledCode |
			aCompiledCode allLiterals do: [ :aLiteral |
				(aLiteral isKindOf: Variable) ifTrue: [
					res := res +  (self literalSizeInMemory: (aLiteral) visited: set).
					res := res +  (self literalSizeInMemory: (aLiteral name) visited: set)
				].
			 ].
	].

	^res
]
