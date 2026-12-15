'From Cuis7.9 [latest update: #8340] on 11 December 2026 at 6:39:38 pm'!
'Description '!
!provides: 'StreamDeckFakes' '0.2.0'!
!requires: 'StreamDeck' '0.1.1' '0.*.*'!
SystemOrganization addCategory: #StreamDeckFakes!


!classDefinition: #StreamDeckInMemoryFile category: #StreamDeckFakes!
Object subclass: #StreamDeckInMemoryFile
	instanceVariableNames: 'contents exists readableByOthers contentsEverReadableByOthers'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckInMemoryFile class' category: #StreamDeckFakes!
StreamDeckInMemoryFile class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckInMemoryFolder category: #StreamDeckFakes!
Object subclass: #StreamDeckInMemoryFolder
	instanceVariableNames: 'filesByName'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckInMemoryFolder class' category: #StreamDeckFakes!
StreamDeckInMemoryFolder class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckInstantUserInterfaceProcess category: #StreamDeckFakes!
Object subclass: #StreamDeckInstantUserInterfaceProcess
	instanceVariableNames: 'debuggedFailureDescriptions debuggerResolution'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckInstantUserInterfaceProcess class' category: #StreamDeckFakes!
StreamDeckInstantUserInterfaceProcess class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckObjectThatDividesByZeroWhileDrawingItself category: #StreamDeckFakes!
Object subclass: #StreamDeckObjectThatDividesByZeroWhileDrawingItself
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckObjectThatDividesByZeroWhileDrawingItself class' category: #StreamDeckFakes!
StreamDeckObjectThatDividesByZeroWhileDrawingItself class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckSquareIconWithBlueFrame category: #StreamDeckFakes!
Object subclass: #StreamDeckSquareIconWithBlueFrame
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckSquareIconWithBlueFrame class' category: #StreamDeckFakes!
StreamDeckSquareIconWithBlueFrame class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckOfflineConnection category: #StreamDeckFakes!
Object subclass: #StreamDeckOfflineConnection
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckOfflineConnection class' category: #StreamDeckFakes!
StreamDeckOfflineConnection class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckClosedOfflineConnection category: #StreamDeckFakes!
StreamDeckOfflineConnection subclass: #StreamDeckClosedOfflineConnection
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckClosedOfflineConnection class' category: #StreamDeckFakes!
StreamDeckClosedOfflineConnection class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckHandedBackOfflineConnection category: #StreamDeckFakes!
StreamDeckOfflineConnection subclass: #StreamDeckHandedBackOfflineConnection
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckHandedBackOfflineConnection class' category: #StreamDeckFakes!
StreamDeckHandedBackOfflineConnection class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckOpenOfflineConnection category: #StreamDeckFakes!
StreamDeckOfflineConnection subclass: #StreamDeckOpenOfflineConnection
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckOpenOfflineConnection class' category: #StreamDeckFakes!
StreamDeckOpenOfflineConnection class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckOfflineWebRequest category: #StreamDeckFakes!
Object subclass: #StreamDeckOfflineWebRequest
	instanceVariableNames: 'content headers response responseArrival connection'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckOfflineWebRequest class' category: #StreamDeckFakes!
StreamDeckOfflineWebRequest class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckOfflineWebResponse category: #StreamDeckFakes!
Object subclass: #StreamDeckOfflineWebResponse
	instanceVariableNames: 'code content'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckOfflineWebResponse class' category: #StreamDeckFakes!
StreamDeckOfflineWebResponse class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckOfflineWebServer category: #StreamDeckFakes!
Object subclass: #StreamDeckOfflineWebServer
	instanceVariableNames: 'actionsByPath listenerPort listenerInterface'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckFakes'!
!classDefinition: 'StreamDeckOfflineWebServer class' category: #StreamDeckFakes!
StreamDeckOfflineWebServer class
	instanceVariableNames: ''!


!StreamDeckInMemoryFile commentStamp: '<historical>'!
Behaves like a FileEntry in the tests, holding its contents in memory.

Like a FileEntry, it can be read by others when it is created, until it is made readable only by its owner. It keeps everything written to it while others could read it, which is how the tests know that a token was never exposed.!

!StreamDeckInMemoryFolder commentStamp: '<historical>'!
Behaves like a DirectoryEntry in the tests, holding its files in memory.

Like a DirectoryEntry, #// answers the file with that name, a missing one if nothing was written to it yet.!

!StreamDeckInstantUserInterfaceProcess commentStamp: '<historical>'!
Evaluates closures right away, in the process that asks for it.

Behaves like StreamDeckUserInterfaceProcess in the tests, without waiting for the user interface.!

!StreamDeckOfflineWebRequest commentStamp: '<historical>'!
Behaves like WebRequest in the tests.

Its content is the body as it arrives over the network, one character per byte, and it keeps the response it is answered with. An evaluation in the user interface process answers later, so #response waits up to two seconds for it.!

!StreamDeckOfflineWebResponse commentStamp: '<historical>'!
The response a StreamDeckOfflineWebRequest was answered with: its code and its content, as a WebResponse holds them.!

!StreamDeckOfflineWebServer commentStamp: '<historical>'!
Behaves like WebServer in the tests, answering only the messages StreamDeckServer sends to it, without opening any socket.

Requests are delivered with #post:to:authorization:, which answers the response.!

!StreamDeckInMemoryFile methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 5:43:41 pm (UTC)'!
appendStreamDo: aClosure

	| appended |

	appended := String streamContents: aClosure.
	exists := true.
	contents := contents, appended.
	self noteWritten: appended! !

!StreamDeckInMemoryFile methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 1:50:04 am (UTC)'!
fileContents

	^contents! !

!StreamDeckInMemoryFile methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 5:43:41 pm (UTC)'!
fileContents: aString

	"Like FileEntry, the file is created anew, so it is readable by others again."

	exists := true.
	readableByOthers := true.
	contents := aString.
	self noteWritten: aString! !

!StreamDeckInMemoryFile methodsFor: 'initialization' stamp: 'CAP 11/Oct/2026, 5:43:41 pm (UTC)'!
initializeContaining: aString existing: isExisting readableByOthers: isReadableByOthers everReadableByOthers: someContents

	contents := aString.
	exists := isExisting.
	readableByOthers := isReadableByOthers.
	contentsEverReadableByOthers := someContents! !

!StreamDeckInMemoryFile methodsFor: 'testing' stamp: 'CAP 11/Oct/2026, 5:10:53 pm (UTC)'!
exists

	^exists! !

!StreamDeckInMemoryFile methodsFor: 'permissions' stamp: 'CAP 11/Oct/2026, 5:10:53 pm (UTC)'!
beReadableOnlyByOwner

	readableByOthers := false! !

!StreamDeckInMemoryFile methodsFor: 'permissions' stamp: 'CAP 11/Oct/2026, 5:43:41 pm (UTC)'!
contentsEverReadableByOthers

	"Everything written to me while anybody but my owner could read me."

	^contentsEverReadableByOthers! !

!StreamDeckInMemoryFile methodsFor: 'permissions' stamp: 'CAP 11/Oct/2026, 5:43:41 pm (UTC)'!
noteWritten: someContents

	readableByOthers ifTrue: [ contentsEverReadableByOthers := contentsEverReadableByOthers, someContents ]! !

!StreamDeckInMemoryFile class methodsFor: 'instance creation' stamp: 'CAP 11/Oct/2026, 5:43:41 pm (UTC)'!
missing

	^self new initializeContaining: '' existing: false readableByOthers: true everReadableByOthers: ''! !

!StreamDeckInMemoryFolder methodsFor: 'initialization' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
initializeHolding: aDictionaryOfFiles

	filesByName := aDictionaryOfFiles! !

!StreamDeckInMemoryFolder methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
// aFileName

	^filesByName at: aFileName ifAbsentPut: [ StreamDeckInMemoryFile missing ]! !

!StreamDeckInMemoryFolder class methodsFor: 'instance creation' stamp: 'CAP 11/Oct/2026, 1:50:04 am (UTC)'!
empty

	^self new initializeHolding: Dictionary new! !

!StreamDeckInstantUserInterfaceProcess methodsFor: 'evaluating' stamp: 'CAP 9/Dec/2026, 7:40:08 pm (UTC)'!
do: aClosure

	aClosure
		on: Error, Halt, Warning
		do: [ :exception | self openDebuggerOn: exception ]! !

!StreamDeckInstantUserInterfaceProcess methodsFor: 'evaluating' stamp: 'CAP 9/Dec/2026, 7:40:08 pm (UTC)'!
openDebuggerOn: anException

	"What nobody handles and the user interface would open a debugger on (an error, a halt or a warning) is noted, and the debugger is resolved as this process was told. What fails while it is resolved opens another one, as in the user interface. A warning about an undeclared name opens nothing: Cuis only writes it on the Transcript."

	(anException isKindOf: UndeclaredVariableWarning) ifTrue: [ ^anException pass ].
	debuggedFailureDescriptions add: anException description.
	[ debuggerResolution value: anException ]
		on: Error, Halt, Warning
		do: [ :exception | self openDebuggerOn: exception ]! !

!StreamDeckInstantUserInterfaceProcess methodsFor: 'initialization' stamp: 'CAP 5/Dec/2026, 10:18:54 pm (UTC)'!
initialize

	debuggedFailureDescriptions := OrderedCollection new! !

!StreamDeckInstantUserInterfaceProcess methodsFor: 'initialization' stamp: 'CAP 5/Dec/2026, 9:09:23 pm (UTC)'!
initializeAbandoningDebuggers

	debuggerResolution := [ :error | error return: nil ]! !

!StreamDeckInstantUserInterfaceProcess methodsFor: 'initialization' stamp: 'CAP 9/Dec/2026, 7:47:11 pm (UTC)'!
initializeProceedingInDebuggersWith: aValue

	"Like the debugger, it proceeds even from a failure that is not resumable."

	debuggerResolution := [ :error | error resumeUnchecked: aValue ]! !

!StreamDeckInstantUserInterfaceProcess methodsFor: 'accessing' stamp: 'CAP 5/Dec/2026, 10:18:54 pm (UTC)'!
debuggedFailureDescriptions

	^debuggedFailureDescriptions asArray! !

!StreamDeckInstantUserInterfaceProcess class methodsFor: 'instance creation' stamp: 'CAP 5/Dec/2026, 9:09:23 pm (UTC)'!
abandoningDebuggers

	"Like someone who closes the debugger without fixing what failed."

	^self new initializeAbandoningDebuggers! !

!StreamDeckInstantUserInterfaceProcess class methodsFor: 'instance creation' stamp: 'CAP 5/Dec/2026, 9:09:23 pm (UTC)'!
proceedingInDebuggersWith: aValue

	"Like someone who fixes what failed in the debugger and proceeds, so the expression that failed answers aValue."

	^self new initializeProceedingInDebuggersWith: aValue! !

!StreamDeckObjectThatDividesByZeroWhileDrawingItself methodsFor: 'drawing' stamp: 'CAP 10/Dec/2026, 2:01:19 am (UTC)'!
drawOnStreamDeckKey: aStreamDeckKeyDisplay

	"Like an object with a bug in how it draws itself on a key."

	1 / 0! !

!StreamDeckSquareIconWithBlueFrame methodsFor: 'drawing' stamp: 'CAP 15/Dec/2026, 12:00:00 pm (UTC)'!
drawOnStreamDeckKey: aStreamDeckKeyDisplay

	"Like the icon of a tool: a red square with a blue frame one pixel wide on its edges, drawn at whatever extent it is given."

	aStreamDeckKeyDisplay showDrawing: [ :anExtent | self drawingAt: anExtent ]! !

!StreamDeckSquareIconWithBlueFrame methodsFor: 'drawing' stamp: 'CAP 15/Dec/2026, 12:00:00 pm (UTC)'!
drawingAt: anExtent

	| drawing |

	drawing := Form extent: anExtent depth: 32.
	drawing fillColor: Color blue.
	drawing fill: (drawing boundingBox insetBy: 1) fillColor: Color red.
	^drawing! !

!StreamDeckOfflineConnection methodsFor: 'reading' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
read: aBody

	self subclassResponsibility! !

!StreamDeckOfflineConnection methodsFor: 'sending' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
send: aSendingClosure

	self subclassResponsibility! !

!StreamDeckOfflineConnection methodsFor: 'handing back' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
handedBack

	"The connection once WebServer goes back to reading it for the next request."

	self subclassResponsibility! !

!StreamDeckClosedOfflineConnection methodsFor: 'reading' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
read: aBody

	^aBody! !

!StreamDeckClosedOfflineConnection methodsFor: 'sending' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
send: aSendingClosure

	"Like WebRequest when the Stream Deck stopped waiting and closed the connection before the answer was sent."

	SocketPrimitiveFailed signal: 'primSocketSendDone: failed'! !

!StreamDeckClosedOfflineConnection methodsFor: 'handing back' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
handedBack

	^self! !

!StreamDeckHandedBackOfflineConnection methodsFor: 'reading' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
read: aBody

	"Like WebRequest, the body is read from the connection, and WebServer already went on reading it for the next request."

	SocketPrimitiveFailed signal: 'primSocketReceiveDataAvailable: failed'! !

!StreamDeckHandedBackOfflineConnection methodsFor: 'sending' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
send: aSendingClosure

	aSendingClosure value! !

!StreamDeckHandedBackOfflineConnection methodsFor: 'handing back' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
handedBack

	^self! !

!StreamDeckOpenOfflineConnection methodsFor: 'reading' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
read: aBody

	^aBody! !

!StreamDeckOpenOfflineConnection methodsFor: 'sending' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
send: aSendingClosure

	aSendingClosure value! !

!StreamDeckOpenOfflineConnection methodsFor: 'handing back' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
handedBack

	^StreamDeckHandedBackOfflineConnection new! !

!StreamDeckOfflineWebRequest methodsFor: 'initialization' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
initializeCarrying: aBody withHeaders: aDictionaryOfHeaders over: aConnection answeredThrough: aSemaphore

	content := aBody.
	headers := aDictionaryOfHeaders.
	connection := aConnection.
	responseArrival := aSemaphore! !

!StreamDeckOfflineWebRequest methodsFor: 'accessing' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
content

	^connection read: content! !

!StreamDeckOfflineWebRequest methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 1:48:11 am (UTC)'!
headerAt: aHeaderName

	^headers at: aHeaderName ifAbsent: [ '' ]! !

!StreamDeckOfflineWebRequest methodsFor: 'responding' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
answer: aResponse

	"The Stream Deck reads the first response to its request; anything sent after it is not an answer to it."

	connection send: [
		response ifNil: [ response := aResponse ].
		responseArrival signal ]! !

!StreamDeckOfflineWebRequest methodsFor: 'responding' stamp: 'CAP 11/Oct/2026, 9:52:39 pm (UTC)'!
bytesSentFor: aStringOrBytes

	"Like WebRequest, a text is sent with one byte per character, whatever encoding it has inside the image."

	^ByteArray withAll: (aStringOrBytes asArray collect: [ :each | each asInteger ])! !

!StreamDeckOfflineWebRequest methodsFor: 'responding' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
handBackToTheConnection

	connection := connection handedBack! !

!StreamDeckOfflineWebRequest methodsFor: 'responding' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
response

	"An evaluation in the user interface process is answered later, from that process."

	(responseArrival waitTimeoutMSecs: 2000) ifTrue: [ ^StreamDeckOfflineWebResponse code: 0 content: 'No response' ].

	^response! !

!StreamDeckOfflineWebRequest methodsFor: 'responding' stamp: 'CAP 11/Oct/2026, 9:51:27 pm (UTC)'!
send200Response: aString

	"Like WebRequest, the answer travels encoded as UTF-8, so it arrives with one character per byte."

	self answer: (StreamDeckOfflineWebResponse code: 200 content: aString asUtf8Bytes asString)! !

!StreamDeckOfflineWebRequest methodsFor: 'responding' stamp: 'CAP 11/Oct/2026, 9:52:39 pm (UTC)'!
sendResponseCode: aCode content: aStringOrBytes type: aContentType close: aBoolean

	self answer: (StreamDeckOfflineWebResponse code: aCode content: (self bytesSentFor: aStringOrBytes) asString)! !

!StreamDeckOfflineWebRequest class methodsFor: 'instance creation' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
carrying: aBody authorizedWith: anAuthorization

	^self carrying: aBody authorizedWith: anAuthorization over: StreamDeckOpenOfflineConnection new! !

!StreamDeckOfflineWebRequest class methodsFor: 'instance creation' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
carrying: aBody authorizedWith: anAuthorization over: aConnection

	^self new
		initializeCarrying: aBody
		withHeaders: (Dictionary new at: 'Authorization' put: anAuthorization; yourself)
		over: aConnection
		answeredThrough: Semaphore new! !

!StreamDeckOfflineWebResponse methodsFor: 'initialization' stamp: 'CAP 11/Oct/2026, 1:48:11 am (UTC)'!
initializeCode: aCode content: aString

	code := aCode.
	content := aString! !

!StreamDeckOfflineWebResponse methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 1:48:11 am (UTC)'!
code

	^code! !

!StreamDeckOfflineWebResponse methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 1:48:11 am (UTC)'!
content

	^content! !

!StreamDeckOfflineWebResponse class methodsFor: 'instance creation' stamp: 'CAP 11/Oct/2026, 1:48:11 am (UTC)'!
code: aCode content: aString

	^self new initializeCode: aCode content: aString! !

!StreamDeckOfflineWebServer methodsFor: 'initialization' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
initializeServing: aDictionaryOfActionsByPath

	actionsByPath := aDictionaryOfActionsByPath! !

!StreamDeckOfflineWebServer methodsFor: 'serving' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
addService: aPath action: aClosure

	actionsByPath at: aPath put: aClosure! !

!StreamDeckOfflineWebServer methodsFor: 'serving' stamp: 'CAP 11/Oct/2026, 9:48:43 pm (UTC)'!
listenOn: aPortNumber interface: anInterfaceAddress

	"Nothing is opened: the port and the interface are only noted, and requests arrive through #post:to:authorization:."

	listenerPort := aPortNumber.
	listenerInterface := anInterfaceAddress! !

!StreamDeckOfflineWebServer methodsFor: 'requesting' stamp: 'CAP 9/Dec/2026, 8:39:10 pm (UTC)'!
deliver: aRequest to: aPath

	"Once the action returns, WebServer goes back to reading the connection for the next request."

	[ (actionsByPath at: aPath) value: aRequest ] ensure: [ aRequest handBackToTheConnection ]! !

!StreamDeckOfflineWebServer methodsFor: 'requesting' stamp: 'CAP 11/Oct/2026, 1:48:11 am (UTC)'!
post: aBody to: aPath authorization: anAuthorization

	| request |

	request := StreamDeckOfflineWebRequest carrying: aBody authorizedWith: anAuthorization.
	self deliver: request to: aPath.

	^request response! !

!StreamDeckOfflineWebServer methodsFor: 'requesting' stamp: 'CAP 9/Dec/2026, 8:49:32 pm (UTC)'!
postClosingTheConnectionBeforeTheAnswer: aBody to: aPath authorization: anAuthorization

	self
		deliver: (StreamDeckOfflineWebRequest carrying: aBody authorizedWith: anAuthorization over: StreamDeckClosedOfflineConnection new)
		to: aPath! !

!StreamDeckOfflineWebServer methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 9:48:43 pm (UTC)'!
listenerInterface

	"Like WebServer, nil until it is told to listen."

	^listenerInterface! !

!StreamDeckOfflineWebServer methodsFor: 'accessing' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
listenerPort

	"Like WebServer, nil until it is told to listen."

	^listenerPort! !

!StreamDeckOfflineWebServer class methodsFor: 'instance creation' stamp: 'CAP 11/Oct/2026, 5:43:41 pm (UTC)'!
withoutServices

	^self new initializeServing: Dictionary new! !
