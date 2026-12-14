'From Cuis7.9 [latest update: #8340] on 20 November 2026 at 6:01:10 pm'!
'Description '!
!provides: 'StreamDeckTests' '0.1.1'!
!requires: 'StreamDeck' '0.1.1' '0.*.*'!
!requires: 'StreamDeckFakes' '0.1.1' '0.*.*'!
SystemOrganization addCategory: #StreamDeckTests!


!classDefinition: #StreamDeckServerIntegrationTest category: #StreamDeckTests!
TestCase subclass: #StreamDeckServerIntegrationTest
	instanceVariableNames: 'temporaryHomeFolder webServer'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckTests'!
!classDefinition: 'StreamDeckServerIntegrationTest class' category: #StreamDeckTests!
StreamDeckServerIntegrationTest class
	instanceVariableNames: ''!

!classDefinition: #StreamDeckServerTest category: #StreamDeckTests!
TestCase subclass: #StreamDeckServerTest
	instanceVariableNames: 'offlineWebServer streamDeckServer'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'StreamDeckTests'!
!classDefinition: 'StreamDeckServerTest class' category: #StreamDeckTests!
StreamDeckServerTest class
	instanceVariableNames: ''!


!StreamDeckServerIntegrationTest commentStamp: '<historical>'!
Tests what the offline tests take for granted: that the real WebServer, its sockets and the files on disk behave as the fakes do.

Works in a temporary folder among the user files of the image, not in the home of the user, and removes it when done.!

!StreamDeckServerTest commentStamp: '<historical>'!
Tests StreamDeckServer and StreamDeckSettingsFile with no contact with the outside.

Requests go through a StreamDeckOfflineWebServer, settings files live in a StreamDeckInMemoryFolder, and the code sent by the Stream Deck is evaluated by a StreamDeckInstantUserInterfaceProcess, except where evaluating in the user interface process is what is being tested.!

!StreamDeckServerIntegrationTest methodsFor: 'running' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
setUp

	temporaryHomeFolder := (DirectoryEntry userBaseDirectory / 'StreamDeckServerIntegrationTest') assureExistence.
	webServer := WebServer new! !

!StreamDeckServerIntegrationTest methodsFor: 'running' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
tearDown

	webServer destroy.
	temporaryHomeFolder recursiveDelete! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
testMissingSettingsFileIsCreatedOnDiskReadableOnlyByItsOwner

	| settingsFile |

	settingsFile := temporaryHomeFolder // '.cuisdeck.json'.
	(StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServer.

	self assert: ((FileIOAccessor default fileMode: settingsFile pathName) printStringBase: 8) equals: '100600'! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:53:21 pm (UTC)'!
testServerCreatedFromASettingsFileOnDiskEvaluatesCodeSentByStreamDeckOverTheNetwork

	| response |

	(temporaryHomeFolder // '.cuisdeck.json') fileContents: '{"port":0,"token":"file-secret"}'.
	((StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServer) start.

	response := WebClient httpDo: [ :client |
		client
			httpPost: 'http://127.0.0.1:', webServer listenerSocket localPort printString, '/evaluations'
			content: '3 + 4' asUtf8Bytes
			type: 'text/plain;charset=UTF-8'
			do: [ :request | request headerAt: 'Authorization' put: 'Bearer file-secret' ] ].

	self assert: response content equals: '7'! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:48:43 pm (UTC)'!
testServerCreatedFromASettingsFileOnDiskListensOnlyOnTheGivenInterface

	(temporaryHomeFolder // '.cuisdeck.json') fileContents: '{"port":0,"token":"file-secret"}'.

	((StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServer) start.

	self assert: webServer listenerSocket localAddress equals: #[127 0 0 1]! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:30:24 pm (UTC)'!
testStoppedServerNoLongerAcceptsConnections

	| streamDeckServer port |

	(temporaryHomeFolder // '.cuisdeck.json') fileContents: '{"port":0,"token":"file-secret"}'.
	streamDeckServer := (StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServer.
	streamDeckServer start.
	port := webServer listenerSocket localPort.

	streamDeckServer stop.

	self assert: (self outcomeOfPostingTo: port) equals: 'refused'! !

!StreamDeckServerIntegrationTest methodsFor: 'requesting' stamp: 'CAP 11/Oct/2026, 9:19:51 pm (UTC)'!
outcomeOfPostingTo: aPortNumber

	^[ 'answered ', (WebClient httpPost: 'http://127.0.0.1:', aPortNumber printString, '/evaluations' content: '' type: 'text/plain') code printString ]
		on: ConnectionRefused
		do: [ :error | 'refused' ]! !

!StreamDeckServerTest methodsFor: 'running' stamp: 'CAP 12/Oct/2026, 12:10:17 am (UTC)'!
setUp

	offlineWebServer := StreamDeckOfflineWebServer withoutServices.
	streamDeckServer := StreamDeckServer
		atPort: 9999
		onInterface: #[127 0 0 1]
		authenticatingWith: 'secret'
		evaluatingIn: StreamDeckInstantUserInterfaceProcess new
		servingWith: offlineWebServer.
	streamDeckServer start! !

!StreamDeckServerTest methodsFor: 'running' stamp: 'CAP 11/Oct/2026, 5:32:25 pm (UTC)'!
tearDown

	Smalltalk removeKey: #StreamDeckProbe ifAbsent: []! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:53:21 pm (UTC)'!
testCodeSentByStreamDeckIsEvaluatedAndItsResultIsAnswered

	| responseToAnAddition responseToAMultiplication |

	responseToAnAddition := self responseToEvaluating: '3 + 4'.
	responseToAMultiplication := self responseToEvaluating: '6 * 9'.

	self assert: responseToAnAddition code equals: 200.
	self assert: responseToAnAddition content equals: '7'.
	self assert: responseToAMultiplication content equals: '54'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:53:21 pm (UTC)'!
testCodeSentByStreamDeckIsEvaluatedInTheUIProcess

	streamDeckServer := StreamDeckServer atPort: 2847 onInterface: #[127 0 0 1] authenticatingWith: 'secret' servingWith: offlineWebServer.
	streamDeckServer start.

	self assert: (self responseToEvaluating: 'UISupervisor isUIProcess: Processor activeProcess') content equals: 'true'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:54:18 pm (UTC)'!
testCodeSentByStreamDeckIsReadAsUtf8

	self assert: (self responseToEvaluating: '''€'' size') content equals: '1'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:53:21 pm (UTC)'!
testCodeSentByStreamDeckThatFailsIsAnsweredWithItsErrorDescription

	| responseToADivisionByZero responseToAnUnknownMessage |

	responseToADivisionByZero := self responseToEvaluating: '3 / 0'.
	responseToAnUnknownMessage := self responseToEvaluating: 'nil foo'.

	self assert: responseToADivisionByZero code equals: 500.
	self assert: responseToADivisionByZero content equals: 'ZeroDivide'.
	self assert: responseToAnUnknownMessage content equals: 'MessageNotUnderstood: UndefinedObject>>foo'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:53:21 pm (UTC)'!
testCodeSentByStreamDeckWithAWrongTokenIsRejectedWithoutBeingEvaluated

	self assert: (self responseToEvaluating: 'Smalltalk at: #StreamDeckProbe put: true' authenticatingWith: 'wrong') code equals: 401.
	self assert: (self responseToEvaluating: 'Smalltalk includesKey: #StreamDeckProbe') content equals: 'false'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:01:42 pm (UTC)'!
testEachMissingSettingsFileIsCreatedWithItsOwnToken

	| oneHomeFolder anotherHomeFolder tokenOfOneHome tokenOfAnotherHome |

	oneHomeFolder := StreamDeckInMemoryFolder empty.
	anotherHomeFolder := StreamDeckInMemoryFolder empty.

	(StreamDeckSettingsFile inHomeFolder: oneHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: offlineWebServer.
	(StreamDeckSettingsFile inHomeFolder: anotherHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: offlineWebServer.
	tokenOfOneHome := self tokenStoredIn: oneHomeFolder.
	tokenOfAnotherHome := self tokenStoredIn: anotherHomeFolder.

	self
		deny: tokenOfOneHome = tokenOfAnotherHome
		description: 'One home folder stores the token ', tokenOfOneHome printString, ' and another one ', tokenOfAnotherHome printString! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:53:07 pm (UTC)'!
testErrorDescriptionIsAnsweredAsUtf8

	| response |

	response := self responseToEvaluating: 'self error: ''Costo: 5 €'''.

	self assert: response content asByteArray equals: 'Error: Costo: 5 €' asUtf8Bytes! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:54:51 pm (UTC)'!
testServerCreatedFromAMissingSettingsFileListensOnTheDefaultPortAndNobodyElseCanReadItsToken

	| homeFolder |

	homeFolder := StreamDeckInMemoryFolder empty.

	streamDeckServer := (StreamDeckSettingsFile inHomeFolder: homeFolder) serverOnInterface: #[127 0 0 1] servingWith: offlineWebServer.
	streamDeckServer start.

	self assert: offlineWebServer listenerPort equals: 2847.
	self assert: (homeFolder // '.cuisdeck.json') contentsEverReadableByOthers equals: ''! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:48:43 pm (UTC)'!
testServerCreatedFromASettingsFileListensOnTheGivenInterface

	| homeFolder webServerOfTheSettingsFile |

	homeFolder := StreamDeckInMemoryFolder empty.
	(homeFolder // '.cuisdeck.json') fileContents: '{"port":5001,"token":"file-secret"}'.
	webServerOfTheSettingsFile := StreamDeckOfflineWebServer withoutServices.

	((StreamDeckSettingsFile inHomeFolder: homeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServerOfTheSettingsFile) start.

	self assert: webServerOfTheSettingsFile listenerInterface equals: #[127 0 0 1]! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
testServerCreatedFromASettingsFileListensOnTheSpecifiedPortAndRequiresTheSpecifiedToken

	| homeFolder |

	homeFolder := StreamDeckInMemoryFolder empty.
	(homeFolder // '.cuisdeck.json') fileContents: '{"port":5001,"token":"file-secret"}'.

	streamDeckServer := (StreamDeckSettingsFile inHomeFolder: homeFolder) serverOnInterface: #[127 0 0 1] servingWith: offlineWebServer.
	streamDeckServer start.

	self assert: offlineWebServer listenerPort equals: 5001.
	self assert: (self responseToEvaluating: '3 + 4' authenticatingWith: 'file-secret') content equals: '7'! !

!StreamDeckServerTest methodsFor: 'evaluating' stamp: 'CAP 5/Oct/2026, 3:24:09 am (UTC)'!
responseToEvaluating: aSourceCode

	^self responseToEvaluating: aSourceCode authenticatingWith: 'secret'! !

!StreamDeckServerTest methodsFor: 'evaluating' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
responseToEvaluating: aSourceCode authenticatingWith: aToken

	"The Stream Deck plugin sends the code encoded as UTF-8, so it arrives with one character per byte."

	^offlineWebServer
		post: aSourceCode asUtf8Bytes asString
		to: '/evaluations'
		authorization: 'Bearer ', aToken! !

!StreamDeckServerTest methodsFor: 'evaluating' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
tokenStoredIn: aHomeFolder

	^(Json readFrom: (aHomeFolder // '.cuisdeck.json') fileContents readStream) at: 'token'! !
