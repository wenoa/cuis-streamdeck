'From Cuis7.9 [latest update: #8340] on 9 December 2026 at 6:16:26 pm'!
'Description '!
!provides: 'StreamDeck' '0.1.1'!
!requires: 'Identities-UUID' '1.11.0' '1.*.*'!
!requires: 'WebClient' '1.39.0' '1.*.*'!
!requires: 'JSON' '1.29.0' '1.*.*'!
!requires: 'OSProcess' '1.37.0' '1.*.*'!
SystemOrganization addCategory: #'StreamDeck-Server'!


!classDefinition: #StreamDeckParser category: #'StreamDeck-Server'!
Parser subclass: #StreamDeckParser
	instanceVariableNames: 'variables'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeck-Server'!
!classDefinition: 'StreamDeckParser class' category: #'StreamDeck-Server'!
StreamDeckParser class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckServer category: #'StreamDeck-Server'!
Object subclass: #StreamDeckServer
	instanceVariableNames: 'interfaceAddress token evaluationProcess webServer variables portNumber'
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
Lets the Stream Deck plugin evaluate Smalltalk code in this image.

Answers POST /evaluations. The body is the code, encoded as UTF-8, and the request has to carry the token in its Authorization header, as Bearer <token>. A request without it is answered 401 and its code is not evaluated.

The code is evaluated in the evaluation process, the user interface process unless another one is given, the same way a Do it in a Workspace would evaluate it. The answer is 200 with the printString of the result, or 500 with the description of the error.

Serves through a WebServer, or anything that answers the same messages, listening on the given port and interface.!

!StreamDeckSettingsFile commentStamp: '<historical>'!
The .cuisdeck.json file of a home folder, which this image and the Stream Deck plugin share to agree on a port and a token.

Creates the server that listens on that port and requires that token. When the file is missing, it is created with the port 2847 and a new random token, and made readable only by its owner before the token is written into it, so that nobody else can ever read the token.!

!StreamDeckUserInterfaceProcess commentStamp: '<historical>'!
Evaluates closures in the user interface process, once it is in a safe state.

That is where the code sent by the Stream Deck runs: windows open and dialogs ask as they would from a Workspace.!

!StreamDeckParser methodsFor: 'initialization' stamp: 'CAP 5/Dec/2026, 8:42:37 pm (UTC)'!
initializeResolvingVariablesIn: aDictionary

	variables := aDictionary! !

!StreamDeckParser methodsFor: 'error correction' stamp: 'CAP 5/Dec/2026, 8:42:54 pm (UTC)'!
correctVariable: proposedVariable interval: aSpot

	proposedVariable first isLowercase ifTrue: [ variables at: proposedVariable ifAbsentPut: [ nil ] ].

	^(variables bindingOf: proposedVariable)
		ifNil: [ super correctVariable: proposedVariable interval: aSpot ]
		ifNotNil: [ :binding | encoder global: binding name: proposedVariable ]! !

!StreamDeckParser class methodsFor: 'instance creation' stamp: 'CAP 5/Dec/2026, 8:42:37 pm (UTC)'!
resolvingVariablesIn: aDictionary

	^self new initializeResolvingVariablesIn: aDictionary! !

!StreamDeckServer methodsFor: 'initialization' stamp: 'CAP 6/Dec/2026, 4:39:41 am (UTC)'!
initializeAtPort: aPortNumber onInterface: anInterfaceAddress authenticatingWith: aToken evaluatingIn: aProcess servingWith: aWebServer

	portNumber := aPortNumber.
	interfaceAddress := anInterfaceAddress.
	token := aToken.
	evaluationProcess := aProcess.
	webServer := aWebServer.
	variables := Dictionary new! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 9/Dec/2026, 7:47:24 pm (UTC)'!
answer: aWebRequest evaluating: aSourceCode

	"A failure opens the debugger, and the request is answered once it is resolved: with the result if it proceeds, with the failure if it is abandoned. A syntax error has nothing to fix in the image, so it is answered right away."

	| failure |

	[ [ [ self answer: aWebRequest with: (self evaluate: aSourceCode) ]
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

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 4/Dec/2026, 10:18:48 pm (UTC)'!
evaluate: aSourceCode

	^Compiler new
		parser: (StreamDeckParser resolvingVariablesIn: variables);
		evaluate: aSourceCode
		in: nil
		to: nil
		notifying: nil
		ifFail: [ nil ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 9/Dec/2026, 8:49:48 pm (UTC)'!
evaluateCodeFromRequest: aWebRequest

	"The code is read before the user interface gets to it: once this action returns, WebServer goes back to reading the connection."

	| sourceCode |

	sourceCode := UnicodeString fromUtf8Bytes: aWebRequest content asByteArray.

	^ evaluationProcess do: [ self answer: aWebRequest evaluating: sourceCode ]! !

!StreamDeckServer methodsFor: 'serving' stamp: 'unknown 14/Oct/2026, 1:16:29 pm (UTC)'!
handleCodeEvaluationRequest: aWebRequest

	^ self ifAuthenticated: aWebRequest do: [
		self evaluateCodeFromRequest: aWebRequest ]! !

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

!StreamDeckServer methodsFor: 'serving' stamp: 'CAP 6/Dec/2026, 4:39:41 am (UTC)'!
start

	webServer
		addService: '/evaluations'
		action: [ :aWebRequest | self handleCodeEvaluationRequest: aWebRequest ].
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

!StreamDeckServer methodsFor: 'variables' stamp: 'CAP 5/Dec/2026, 8:42:37 pm (UTC)'!
at: aName put: anObject

	variables at: aName put: anObject! !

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

!StreamDeckServer class methodsFor: 'class initialization' stamp: 'CAP 13/Oct/2026, 7:24:18 pm (UTC)'!
initialize

	Smalltalk
		addToStartUpList: self;
		addToShutDownList: self.
	self startThisServer! !

!StreamDeckServer class methodsFor: 'class initialization' stamp: 'CAP 13/Oct/2026, 8:21:06 pm (UTC)'!
unload

	self stopThisServer! !

!StreamDeckServer class methodsFor: 'system startup' stamp: 'CAP 6/Dec/2026, 4:28:33 am (UTC)'!
restartThisServer

	"The settings file is read again, so a token the Stream Deck plugin regenerated is taken. The variables of the server are kept."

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

!StreamDeckServer class methodsFor: 'variables' stamp: 'CAP 5/Dec/2026, 11:02:59 pm (UTC)'!
at: aName put: anObject

	ThisServer at: aName put: anObject! !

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

!Object methodsFor: '*StreamDeck' stamp: 'CAP 5/Dec/2026, 11:02:54 pm (UTC)'!
sendToStreamDeckAs: aSymbol

	StreamDeckServer at: aSymbol put: self! !

!FileEntry methodsFor: '*StreamDeck' stamp: 'CAP 12/Oct/2026, 12:11:11 am (UTC)'!
beReadableOnlyByOwner

	FileIOAccessor default primitiveChangeMode: self pathName asUtf8Bytes mode: 8r600! !
StreamDeckServer initialize!
