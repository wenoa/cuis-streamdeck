'From Cuis7.9 [latest update: #8340] on 11 December 2026 at 6:39:38 pm'!
'Description '!
!provides: 'StreamDeck' '0.2.0'!
!requires: 'OSProcess' '1.37.0' '1.*.*'!
!requires: 'Identities-UUID' '1.11.0' '1.*.*'!
!requires: 'WebClient' '1.39.0' '1.*.*'!
!requires: 'JSON' '1.29.0' '1.*.*'!
!requires: 'Graphics-Files-Additional' '1.30.0' '1.*.*'!
SystemOrganization addCategory: #'StreamDeck-Server'!
SystemOrganization addCategory: #StreamDeck!


!classDefinition: #StreamDeckParser category: #'StreamDeck-Server'!
Parser subclass: #StreamDeckParser
	instanceVariableNames: 'bindings'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckParser class' category: #'StreamDeck-Server'!
StreamDeckParser class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckBindings category: #'StreamDeck-Server'!
Object subclass: #StreamDeckBindings
	instanceVariableNames: 'objectsByName'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckBindings class' category: #'StreamDeck-Server'!
StreamDeckBindings class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckKeyDisplay category: #'StreamDeck-Server'!
Object subclass: #StreamDeckKeyDisplay
	instanceVariableNames: 'picture'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckKeyDisplay class' category: #'StreamDeck-Server'!
StreamDeckKeyDisplay class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckKeyPicture category: #'StreamDeck-Server'!
Object subclass: #StreamDeckKeyPicture
	instanceVariableNames: 'form'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckKeyPicture class' category: #'StreamDeck-Server'!
StreamDeckKeyPicture class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckNoKeyPicture category: #'StreamDeck-Server'!
Object subclass: #StreamDeckNoKeyPicture
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckNoKeyPicture class' category: #'StreamDeck-Server'!
StreamDeckNoKeyPicture class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckServer category: #'StreamDeck-Server'!
Object subclass: #StreamDeckServer
	instanceVariableNames: 'interfaceAddress token evaluationProcess webServer bindings portNumber'
	classVariableNames: 'ThisServer'
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckServer class' category: #'StreamDeck-Server'!
StreamDeckServer class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckSettingsFile category: #'StreamDeck-Server'!
Object subclass: #StreamDeckSettingsFile
	instanceVariableNames: 'file'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckSettingsFile class' category: #'StreamDeck-Server'!
StreamDeckSettingsFile class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckUserInterfaceProcess category: #'StreamDeck-Server'!
Object subclass: #StreamDeckUserInterfaceProcess
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckUserInterfaceProcess class' category: #'StreamDeck-Server'!
StreamDeckUserInterfaceProcess class
	instanceVariableNames: ''!


!StreamDeckServer commentStamp: '<historical>'!
Lets the Stream Deck plugin evaluate Smalltalk code in this image, and draw objects on its keys.

Answers POST /evaluations and POST /displays. The body is the code, encoded as UTF-8, and the request has to carry the token in its Authorization header, as Bearer <token>. A request without it is answered 401 and its code is not evaluated.

The code is evaluated in the evaluation process, the user interface process unless another one is given, the same way a Do it in a Workspace would evaluate it. /evaluations answers 200 with the printString of the result. /displays asks the result to draw itself on a key with #drawOnStreamDeckKey:, and answers 200 with what it drew, as a PNG in a data URL, or 204 when it drew nothing. Either answers 500 with the description of the error when the code fails.

Serves through a WebServer, or anything that answers the same messages, listening on the given port and interface.!

!StreamDeckSettingsFile commentStamp: '<historical>'!
The .cuisdeck.json file of a home folder, which this image and the Stream Deck plugin share to agree on a port and a token.

Creates the server that listens on that port and requires that token. When the file is missing, it is created with the port 2847 and a new random token, and made readable only by its owner before the token is written into it, so that nobody else can ever read the token.!

!StreamDeckUserInterfaceProcess commentStamp: '<historical>'!
Evaluates closures in the user interface process, once it is in a safe state.

That is where the code sent by the Stream Deck runs: windows open and dialogs ask as they would from a Workspace.!

!StreamDeckParser methodsFor: 'initialization' stamp: 'CAP 5/Dec/2026, 8:42:37 pm (UTC)'!
initializeResolvingVariablesIn: someBindings

	bindings := someBindings! !

!StreamDeckParser methodsFor: 'error correction' stamp: 'CAP 14/Dec/2026, 12:00:00 pm (UTC)'!
correctVariable: proposedVariable interval: aSpot

	^encoder
		global: (bindings
			bindingOf: proposedVariable
			assigned: self isAssigning
			ifNone: [ ^self notify: (self class unknownNameDescription: proposedVariable) at: aSpot first ])
		name: proposedVariable! !

!StreamDeckParser methodsFor: 'error correction' stamp: 'CAP 14/Dec/2026, 12:00:00 pm (UTC)'!
isAssigning

	"The variable being corrected was just read, so the token that follows it says whether it is assigned."

	^hereType == #leftArrow! !

!StreamDeckParser class methodsFor: 'instance creation' stamp: 'CAP 5/Dec/2026, 8:42:37 pm (UTC)'!
resolvingVariablesIn: someBindings

	^self new initializeResolvingVariablesIn: someBindings! !

!StreamDeckParser class methodsFor: 'error descriptions' stamp: 'CAP 14/Dec/2026, 12:00:00 pm (UTC)'!
unknownNameDescription: aName

	^'Unknown name: ', aName! !

!StreamDeckKeyDisplay methodsFor: 'responding' stamp: 'CAP 10/Dec/2026, 2:04:49 am (UTC)'!
answer: aWebRequest through: aStreamDeckServer

	picture answer: aWebRequest through: aStreamDeckServer! !

!StreamDeckKeyDisplay methodsFor: 'initialization' stamp: 'CAP 10/Dec/2026, 1:49:13 am (UTC)'!
initialize

	picture := StreamDeckNoKeyPicture new! !

!StreamDeckKeyDisplay methodsFor: 'drawing' stamp: 'CAP 11/Dec/2026, 8:23:04 pm (UTC)'!
showDrawingOf: anExtent drawnAt: aDrawingClosure

	"The drawing is made at the extent that fills the key in its longest side, keeping its proportions, and centered on the key."

	picture := StreamDeckKeyPicture showing: (self centered: (aDrawingClosure value: (self extentFitting: anExtent)))! !

!StreamDeckKeyDisplay methodsFor: 'accessing' stamp: 'CAP 10/Dec/2026, 1:58:33 am (UTC)'!
extent

	"Stream Deck scales a key picture to the key of each model; 144 by 144 pixels looks sharp on all of them."

	^144@144! !

!StreamDeckKeyDisplay methodsFor: 'private' stamp: 'CAP 11/Dec/2026, 7:24:37 pm (UTC)'!
centered: aForm

	"The form is centered on the key; the rest of the key stays transparent."

	| centeredForm |

	centeredForm := Form extent: self extent depth: 32.
	centeredForm
		copy: aForm boundingBox
		from: aForm
		to: self extent - aForm extent // 2
		rule: Form over.
	^centeredForm! !

!StreamDeckKeyDisplay methodsFor: 'private' stamp: 'CAP 11/Dec/2026, 7:24:57 pm (UTC)'!
extentFitting: anExtent

	"The extent of a drawing of anExtent scaled to fill the key in its longest side, keeping its proportions."

	^anExtent * (self extent x / anExtent x min: self extent y / anExtent y)! !

!StreamDeckKeyPicture methodsFor: 'initialization' stamp: 'CAP 10/Dec/2026, 1:58:33 am (UTC)'!
initializeShowing: aForm

	form := aForm! !

!StreamDeckKeyPicture methodsFor: 'responding' stamp: 'CAP 10/Dec/2026, 2:04:49 am (UTC)'!
answer: aWebRequest through: aStreamDeckServer

	aStreamDeckServer answer: aWebRequest withKeyPicture: self dataUrl! !

!StreamDeckKeyPicture methodsFor: 'responding' stamp: 'CAP 10/Dec/2026, 1:56:38 am (UTC)'!
dataUrl

	"The Stream Deck takes a key picture as a PNG in a data URL."

	| png |

	png := ByteArray streamContents: [ :stream | PNGReadWriter putForm: form onStream: stream ].
	^'data:image/png;base64,', (Base64MimeConverter mimeEncode: png readStream multiLine: false) contents! !

!StreamDeckKeyPicture class methodsFor: 'instance creation' stamp: 'CAP 10/Dec/2026, 1:58:33 am (UTC)'!
showing: aForm

	^self new initializeShowing: aForm! !

!StreamDeckNoKeyPicture methodsFor: 'responding' stamp: 'CAP 10/Dec/2026, 2:04:49 am (UTC)'!
answer: aWebRequest through: aStreamDeckServer

	aStreamDeckServer answerWithoutKeyPicture: aWebRequest! !

!StreamDeckServer methodsFor: 'initialization' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
initializeAtPort: aPortNumber onInterface: anInterfaceAddress authenticatingWith: aToken evaluatingIn: aProcess servingWith: aWebServer

	portNumber := aPortNumber.
	interfaceAddress := anInterfaceAddress.
	token := aToken.
	evaluationProcess := aProcess.
	webServer := aWebServer.
	bindings := StreamDeckBindings new! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 10/Dec/2026, 2:04:49 am (UTC)'!
answer: aWebRequest displaying: anObject

	| display |

	display := StreamDeckKeyDisplay new.
	anObject drawOnStreamDeckKey: display.
	display answer: aWebRequest through: self! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 10/Dec/2026, 2:03:15 am (UTC)'!
answer: aWebRequest evaluating: aSourceCode answeringTheResultWith: anAnsweringClosure

	"A failure opens the debugger, and the request is answered once it is resolved: with the result if it proceeds, with the failure if it is abandoned. A syntax error has nothing to fix in the image, so it is answered right away."

	| failure |

	[ [ [ anAnsweringClosure value: (self evaluate: aSourceCode) ]
			on: SyntaxErrorNotification
			do: [ :error | self answer: aWebRequest failingWith: error ] ]
		on: Error, Halt, Warning
		do: [ :error |
			failure := error.
			error pass ] ]
			ifCurtailed: [ self answer: aWebRequest failingWith: failure ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 9/Dec/2026, 7:53:03 pm (UTC)'!
answer: aWebRequest failingWith: anError

	self whileTheStreamDeckWaits: [
		self respondTo: aWebRequest withCode: 500 andContent: anError description asUtf8Bytes ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 9/Dec/2026, 7:53:08 pm (UTC)'!
answer: aWebRequest with: aResult

	self whileTheStreamDeckWaits: [ aWebRequest send200Response: aResult printString ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 10/Dec/2026, 2:04:49 am (UTC)'!
answer: aWebRequest withKeyPicture: aDataUrl

	self whileTheStreamDeckWaits: [ self respondTo: aWebRequest withCode: 200 andContent: aDataUrl ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 10/Dec/2026, 2:04:49 am (UTC)'!
answerWithoutKeyPicture: aWebRequest

	"Nothing was drawn: the key keeps its icon."

	self whileTheStreamDeckWaits: [ self respondTo: aWebRequest withCode: 204 andContent: '' ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
evaluate: aSourceCode

	^Compiler new
		parser: bindings parser;
		evaluate: aSourceCode
		in: nil
		to: nil
		notifying: nil
		ifFail: [ nil ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 10/Dec/2026, 2:03:15 am (UTC)'!
evaluateCodeFromRequest: aWebRequest answeringTheResultWith: anAnsweringClosure

	"The code is read before the user interface gets to it: once this action returns, WebServer goes back to reading the connection."

	| sourceCode |

	sourceCode := UnicodeString fromUtf8Bytes: aWebRequest content asByteArray.

	^ evaluationProcess do: [ self answer: aWebRequest evaluating: sourceCode answeringTheResultWith: anAnsweringClosure ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 11/Dec/2026, 9:39:16 pm (UTC)'!
handleBindingsRequest: aWebRequest

	^ self ifAuthenticated: aWebRequest do: [
		self respondTo: aWebRequest withCode: 200 andContent: bindings jsonListing asUtf8Bytes ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 10/Dec/2026, 2:03:15 am (UTC)'!
handleCodeEvaluationRequest: aWebRequest

	^ self ifAuthenticated: aWebRequest do: [
		self
			evaluateCodeFromRequest: aWebRequest
			answeringTheResultWith: [ :aResult | self answer: aWebRequest with: aResult ] ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 10/Dec/2026, 2:03:15 am (UTC)'!
handleDisplayRequest: aWebRequest

	^ self ifAuthenticated: aWebRequest do: [
		self
			evaluateCodeFromRequest: aWebRequest
			answeringTheResultWith: [ :anObject | self answer: aWebRequest displaying: anObject ] ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'unknown 14/Oct/2026, 1:12:41 pm (UTC)'!
ifAuthenticated: aWebRequest do: aClosure

	(aWebRequest headerAt: 'Authorization') = ('Bearer ', token)
		ifTrue: aClosure
		ifFalse: [ self respondTo: aWebRequest withCode: 401 andContent: '' ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'unknown 14/Oct/2026, 12:50:16 pm (UTC)'!
respondTo: aWebRequest withCode: aResponseCode andContent: aResponseContent

	^ aWebRequest
		sendResponseCode: aResponseCode
		content: aResponseContent
		type: 'text/plain; charset=utf-8'
		close: false! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 6/Dec/2026, 4:39:41 am (UTC)'!
restartAtPort: aPortNumber authenticatingWith: aToken

	self stop.
	portNumber := aPortNumber.
	token := aToken.
	self start! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 6/Dec/2026, 4:39:41 am (UTC)'!
restartWith: aSettingsFile

	aSettingsFile restart: self! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 11/Dec/2026, 8:58:26 pm (UTC)'!
start

	webServer
		addService: '/evaluations'
		action: [ :aWebRequest | self handleCodeEvaluationRequest: aWebRequest ].
	webServer
		addService: '/displays'
		action: [ :aWebRequest | self handleDisplayRequest: aWebRequest ].
	webServer
		addService: '/bindings'
		action: [ :aWebRequest | self handleBindingsRequest: aWebRequest ].
	webServer listenOn: portNumber interface: interfaceAddress! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 12/Oct/2026, 1:20:07 am (UTC)'!
stop

	webServer destroy ! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 9/Dec/2026, 8:49:40 pm (UTC)'!
whileTheStreamDeckWaits: anAnsweringClosure

	"If the Stream Deck stopped waiting and closed the connection, there is nobody to answer."

	anAnsweringClosure
		on: SocketPrimitiveFailed
		do: [ :closedConnection | closedConnection return: nil ]! !

!StreamDeckServer methodsFor: 'variables' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
bind: anObject as: aName

	bindings bind: anObject as: aName! !

!StreamDeckServer methodsFor: 'variables' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
unbind: anObject

	bindings unbind: anObject! !

!StreamDeckBindings methodsFor: 'initialization' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
initialize

	objectsByName := Dictionary new! !

!StreamDeckBindings methodsFor: 'binding' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
bind: anObject as: aName

	objectsByName at: aName put: anObject! !

!StreamDeckBindings methodsFor: 'binding' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
unbind: anObject

	objectsByName keysAndValuesRemove: [ :aName :boundObject | boundObject == anObject ]! !

!StreamDeckBindings methodsFor: 'evaluating' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
parser

	^StreamDeckParser resolvingVariablesIn: self! !

!StreamDeckBindings methodsFor: 'evaluating' stamp: 'CAP 14/Dec/2026, 12:00:00 pm (UTC)'!
bindingOf: aName assigned: isAssigned ifNone: aClosure

	"Only code that assigns a variable name binds it; the compiler needs its binding before the assignment runs."

	(isAssigned and: [ aName first isLowercase ]) ifTrue: [ objectsByName at: aName ifAbsentPut: [ nil ] ].
	^(objectsByName bindingOf: aName) ifNil: aClosure! !

!StreamDeckBindings methodsFor: 'printing' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
jsonListing

	"Each binding by its name, described by the printString of its object, in alphabetical order."

	^Json render: ((objectsByName keys asSortedCollection: [ :aName :anotherName | aName asString <= anotherName asString ])
		collect: [ :aName |
			Dictionary new
				at: 'name' put: aName asString;
				at: 'description' put: (objectsByName at: aName) printString;
				yourself ]) asArray! !

!StreamDeckServer class methodsFor: 'instance creation' stamp: 'CAP 12/Oct/2026, 12:11:08 am (UTC)'!
atPort: aPortNumber onInterface: anInterfaceAddress authenticatingWith: aToken evaluatingIn: aProcess servingWith: aWebServer

	^self new
		initializeAtPort: aPortNumber
		onInterface: anInterfaceAddress
		authenticatingWith: aToken
		evaluatingIn: aProcess
		servingWith: aWebServer! !

!StreamDeckServer class methodsFor: 'instance creation' stamp: 'CAP 12/Oct/2026, 12:11:08 am (UTC)'!
atPort: aPortNumber onInterface: anInterfaceAddress authenticatingWith: aToken servingWith: aWebServer

	^self
		atPort: aPortNumber
		onInterface: anInterfaceAddress
		authenticatingWith: aToken
		evaluatingIn: StreamDeckUserInterfaceProcess new
		servingWith: aWebServer! !

!StreamDeckServer class methodsFor: 'class initialization' stamp: 'CAP 11/Dec/2026, 6:00:00 pm (UTC)'!
initialize

	Smalltalk
		addToStartUpList: self;
		addToShutDownList: self.
	self startThisServer! !

!StreamDeckServer class methodsFor: 'class initialization' stamp: 'CAP 13/Oct/2026, 8:21:06 pm (UTC)'!
unload

	self stopThisServer! !

!StreamDeckServer class methodsFor: 'system startup' stamp: 'CAP 11/Dec/2026, 9:39:16 pm (UTC)'!
restartThisServer

	"The settings file is read again, so a token the Stream Deck plugin regenerated is taken. The bindings of the server are kept."

	Socket initializeNetwork.
	ThisServer restartWith: self settingsFile! !

!StreamDeckServer class methodsFor: 'system startup' stamp: 'CAP 6/Dec/2026, 12:13:23 am (UTC)'!
settingsFile

	^StreamDeckSettingsFile inHomeFolder: '~' asDirectoryEntry! !

!StreamDeckServer class methodsFor: 'system startup' stamp: 'CAP 13/Oct/2026, 8:21:06 pm (UTC)'!
shutDown: isQuitting

	"Saving the image without quitting also runs the shut down list, and stopping the server then would leave it stopped."

	isQuitting ifTrue: [ self stopThisServer ]! !

!StreamDeckServer class methodsFor: 'system startup' stamp: 'CAP 6/Dec/2026, 12:13:23 am (UTC)'!
startThisServer

	"The settings file is read on every start, so a token the Stream Deck plugin regenerated is taken."

	Socket initializeNetwork.
	ThisServer := self settingsFile serverOnInterface: #[127 0 0 1] servingWith: WebServer new.
	ThisServer start! !

!StreamDeckServer class methodsFor: 'system startup' stamp: 'CAP 13/Oct/2026, 8:21:06 pm (UTC)'!
startUp: isResuming

	"Saving the image without quitting also runs the start up list, with isResuming false, and the server is still running then.
	A server saved running in the image comes back listening on the port it had, so it is restarted to read the settings file again."

	isResuming ifTrue: [ self restartThisServer ]! !

!StreamDeckServer class methodsFor: 'system startup' stamp: 'CAP 13/Oct/2026, 8:21:06 pm (UTC)'!
stopThisServer

	ThisServer stop! !

!StreamDeckServer class methodsFor: 'variables' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
bind: anObject as: aName

	ThisServer bind: anObject as: aName! !

!StreamDeckServer class methodsFor: 'variables' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
unbind: anObject

	ThisServer unbind: anObject! !

!StreamDeckServer class methodsFor: 'variables' stamp: 'CAP 5/Dec/2026, 11:04:06 pm (UTC)'!
serving: aServer during: aClosure

	"Lets aServer be the one of this image while aClosure runs, and puts back the one that was."

	| runningServer |

	runningServer := ThisServer.
	ThisServer := aServer.
	aClosure ensure: [ ThisServer := runningServer ]! !

!StreamDeckSettingsFile methodsFor: 'serving' stamp: 'CAP 6/Dec/2026, 4:39:41 am (UTC)'!
restart: aServer

	| settings |

	settings := self settings.

	aServer
		restartAtPort: (settings at: 'port')
		authenticatingWith: (settings at: 'token')! !

!StreamDeckSettingsFile methodsFor: 'serving' stamp: 'CAP 6/Dec/2026, 4:39:41 am (UTC)'!
serverOnInterface: anInterfaceAddress servingWith: aWebServer

	| settings |

	settings := self settings.

	^StreamDeckServer
		atPort: (settings at: 'port')
		onInterface: anInterfaceAddress
		authenticatingWith: (settings at: 'token')
		servingWith: aWebServer! !

!StreamDeckSettingsFile methodsFor: 'initialization' stamp: 'CAP 11/Oct/2026, 3:17:33 am (UTC)'!
initializeStoredIn: aFile

	file := aFile! !

!StreamDeckSettingsFile methodsFor: 'storing' stamp: 'CAP 12/Oct/2026, 12:11:10 am (UTC)'!
storeANewToken

	"The file is created empty and made readable only by its owner before the token is written, so the token is never readable by anybody else."

	file fileContents: ''.
	file beReadableOnlyByOwner.
	file appendStreamDo: [ :stream | stream nextPutAll: '{"port":2847,"token":"', UUID new asString, '"}' ]! !

!StreamDeckSettingsFile methodsFor: 'private' stamp: 'CAP 6/Dec/2026, 4:39:41 am (UTC)'!
settings

	file exists ifFalse: [ self storeANewToken ].
	^Json readFrom: file fileContents readStream! !

!StreamDeckSettingsFile class methodsFor: 'instance creation' stamp: 'CAP 12/Oct/2026, 12:11:08 am (UTC)'!
inHomeFolder: aHomeFolder

	^self new initializeStoredIn: aHomeFolder // '.cuisdeck.json'! !

!StreamDeckUserInterfaceProcess methodsFor: 'evaluating' stamp: 'CAP 12/Oct/2026, 12:11:11 am (UTC)'!
do: aClosure

	UISupervisor whenUIinSafeState: aClosure! !

!Object methodsFor: '*StreamDeck' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
sendToStreamDeckAs: aSymbol

	StreamDeckServer bind: self as: aSymbol! !

!Object methodsFor: '*StreamDeck' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
removeFromStreamDeck

	StreamDeckServer unbind: self! !

!Object methodsFor: '*StreamDeck' stamp: 'CAP 10/Dec/2026, 1:48:14 am (UTC)'!
drawOnStreamDeckKey: aStreamDeckKeyDisplay

	"An object draws nothing on a Stream Deck key unless it says how it looks there."! !

!Morph methodsFor: '*StreamDeck' stamp: 'CAP 11/Dec/2026, 8:23:04 pm (UTC)'!
drawOnStreamDeckKey: aStreamDeckKeyDisplay

	aStreamDeckKeyDisplay
		showDrawingOf: self findFullBoundsInOwner extent
		drawnAt: [ :anExtent | self imageFormVG: anExtent depth: 32 ]! !

!FileEntry methodsFor: '*StreamDeck' stamp: 'CAP 12/Oct/2026, 12:11:11 am (UTC)'!
beReadableOnlyByOwner

	FileIOAccessor default primitiveChangeMode: self pathName asUtf8Bytes mode: 8r600! !
StreamDeckServer initialize!
