'From Cuis7.9 [latest update: #8340] on 11 December 2026 at 6:39:38 pm'!
'Description '!
!provides: 'StreamDeckTests' '0.2.0'!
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
	instanceVariableNames: 'offlineWebServer streamDeckServer userInterfaceProcess'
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

!StreamDeckServerIntegrationTest methodsFor: 'running' stamp: 'CAP 6/Dec/2026, 4:28:57 am (UTC)'!
setUp

	temporaryHomeFolder := (DirectoryEntry userBaseDirectory / 'StreamDeckServerIntegrationTest') assureExistence.
	webServer := WebServer new! !

!StreamDeckServerIntegrationTest methodsFor: 'running' stamp: 'CAP 6/Dec/2026, 4:29:17 am (UTC)'!
settingsFileWithPort: aPortNumber token: aToken

	(temporaryHomeFolder // '.cuisdeck.json') fileContents: '{"port":', aPortNumber printString, ',"token":"', aToken, '"}'.
	^StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder! !

!StreamDeckServerIntegrationTest methodsFor: 'running' stamp: 'CAP 6/Dec/2026, 4:28:57 am (UTC)'!
tearDown

	webServer destroy.
	temporaryHomeFolder recursiveDelete! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 8:38:02 pm (UTC)'!
testMissingSettingsFileIsCreatedOnDiskReadableOnlyByItsOwner

	| settingsFile |

	settingsFile := temporaryHomeFolder // '.cuisdeck.json'.
	(StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServer.

	self assert: ((FileIOAccessor default fileMode: settingsFile pathName) printStringBase: 8) equals: '100600'! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 6/Dec/2026, 4:40:02 am (UTC)'!
testRestartedServerAcceptsTheTokenItsSettingsFileHasWhenRestarted

	| streamDeckServer |

	streamDeckServer := (self settingsFileWithPort: 0 token: 'file-secret') serverOnInterface: #[127 0 0 1] servingWith: webServer.
	streamDeckServer start.

	streamDeckServer restartWith: (self settingsFileWithPort: 0 token: 'new-secret').

	self assert: (self contentOfPosting: '3 + 4' to: webServer authorizedWith: 'new-secret') equals: '7'! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
testRestartedServerStillEvaluatesCodeUsingAVariableRegisteredBeforeTheRestart

	| streamDeckServer |

	streamDeckServer := (self settingsFileWithPort: 0 token: 'file-secret') serverOnInterface: #[127 0 0 1] servingWith: webServer.
	streamDeckServer start.
	StreamDeckServer serving: streamDeckServer during: [ 3 sendToStreamDeckAs: #three ].

	streamDeckServer restartWith: (self settingsFileWithPort: 0 token: 'file-secret').

	self assert: (self contentOfPosting: 'three' to: webServer authorizedWith: 'file-secret') equals: '3'! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:53:21 pm (UTC)'!
testServerCreatedFromASettingsFileOnDiskEvaluatesCodeSentByStreamDeckOverTheNetwork

	(temporaryHomeFolder // '.cuisdeck.json') fileContents: '{"port":0,"token":"file-secret"}'.
	((StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServer) start.

	self assert: (self contentOfPosting: '3 + 4' to: webServer authorizedWith: 'file-secret') equals: '7'! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:48:43 pm (UTC)'!
testServerCreatedFromASettingsFileOnDiskListensOnlyOnTheGivenInterface

	(temporaryHomeFolder // '.cuisdeck.json') fileContents: '{"port":0,"token":"file-secret"}'.

	((StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServer) start.

	self assert: webServer listenerSocket localAddress equals: #[127 0 0 1]! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 6/Dec/2026, 4:36:33 am (UTC)'!
testServerListensOnThePortItsSettingsFileHasWhenRestarted

	| ports streamDeckServer |

	ports := self freePorts: 2.
	streamDeckServer := (self settingsFileWithPort: ports first token: 'file-secret') serverOnInterface: #[127 0 0 1] servingWith: webServer.
	streamDeckServer start.

	streamDeckServer restartWith: (self settingsFileWithPort: ports last token: 'file-secret').

	self assert: (self contentOfPosting: '3 + 4' toPort: ports last authorizedWith: 'file-secret') equals: '7'! !

!StreamDeckServerIntegrationTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:30:24 pm (UTC)'!
testStoppedServerNoLongerAcceptsConnections

	| streamDeckServer port |

	(temporaryHomeFolder // '.cuisdeck.json') fileContents: '{"port":0,"token":"file-secret"}'.
	streamDeckServer := (StreamDeckSettingsFile inHomeFolder: temporaryHomeFolder) serverOnInterface: #[127 0 0 1] servingWith: webServer.
	streamDeckServer start.
	port := webServer listenerSocket localPort.

	streamDeckServer stop.

	self assert: (self outcomeOfPostingTo: port) equals: 'refused'! !

!StreamDeckServerIntegrationTest methodsFor: 'requesting' stamp: 'CAP 6/Dec/2026, 2:44:48 am (UTC)'!
contentOfPosting: aSourceCode to: aWebServer authorizedWith: aToken

	^self contentOfPosting: aSourceCode toPort: aWebServer listenerSocket localPort authorizedWith: aToken! !

!StreamDeckServerIntegrationTest methodsFor: 'requesting' stamp: 'CAP 6/Dec/2026, 2:44:48 am (UTC)'!
contentOfPosting: aSourceCode toPort: aPortNumber authorizedWith: aToken

	^(WebClient httpDo: [ :client |
		client
			httpPost: 'http://127.0.0.1:', aPortNumber printString, '/evaluations'
			content: aSourceCode asUtf8Bytes
			type: 'text/plain;charset=UTF-8'
			do: [ :request | request headerAt: 'Authorization' put: 'Bearer ', aToken ] ]) content! !

!StreamDeckServerIntegrationTest methodsFor: 'requesting' stamp: 'CAP 6/Dec/2026, 4:29:17 am (UTC)'!
freePorts: aCount

	"The ports are taken all at once and then freed, so they are different from each other."

	| probes ports |

	probes := (1 to: aCount) collect: [ :each | WebServer new listenOn: 0 interface: #[127 0 0 1]; yourself ].
	ports := probes collect: [ :each | each listenerSocket localPort ].
	probes do: [ :each | each destroy ].
	^ports! !

!StreamDeckServerIntegrationTest methodsFor: 'requesting' stamp: 'CAP 11/Oct/2026, 9:19:51 pm (UTC)'!
outcomeOfPostingTo: aPortNumber

	^[ 'answered ', (WebClient httpPost: 'http://127.0.0.1:', aPortNumber printString, '/evaluations' content: '' type: 'text/plain') code printString ]
		on: ConnectionRefused
		do: [ :error | 'refused' ]! !

!StreamDeckServerTest methodsFor: 'running' stamp: 'CAP 11/Dec/2026, 6:24:38 pm (UTC)'!
performTest

	"Objects sent to Stream Deck while the test runs reach the server of the test."

	StreamDeckServer serving: streamDeckServer during: [ super performTest ]! !

!StreamDeckServerTest methodsFor: 'running' stamp: 'CAP 9/Dec/2026, 9:16:22 pm (UTC)'!
setUp

	offlineWebServer := StreamDeckOfflineWebServer withoutServices.
	self startServerEvaluatingIn: StreamDeckInstantUserInterfaceProcess abandoningDebuggers! !

!StreamDeckServerTest methodsFor: 'running' stamp: 'CAP 9/Dec/2026, 9:16:22 pm (UTC)'!
startServerEvaluatingIn: aUserInterfaceProcess

	userInterfaceProcess := aUserInterfaceProcess.
	streamDeckServer := StreamDeckServer
		atPort: 9999
		onInterface: #[127 0 0 1]
		authenticatingWith: 'secret'
		evaluatingIn: userInterfaceProcess
		servingWith: offlineWebServer.
	streamDeckServer start! !

!StreamDeckServerTest methodsFor: 'running' stamp: 'CAP 4/Dec/2026, 10:36:13 pm (UTC)'!
tearDown

	Smalltalk removeKey: #StreamDeckProbe ifAbsent: []! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 10/Dec/2026, 2:02:52 am (UTC)'!
testAKeyWhoseObjectFailsToBeEvaluatedIsDrawnAsTheObjectTheDebuggerProceedsWith

	| clock response |

	clock := BorderedBoxMorph new.
	clock morphExtent: 60@40; color: Color red; borderWidth: 0.
	self startServerEvaluatingIn: (StreamDeckInstantUserInterfaceProcess proceedingInDebuggersWith: clock).

	response := self responseToDisplaying: '3 / 0'.

	self assert: response code equals: 200.
	self assert: ((self pictureIn: response content) colorAt: 72@72) equals: Color red! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 15/Dec/2026, 12:00:00 pm (UTC)'!
testARegisteredSquareIconDrawnAtTheExtentTheKeyGivesItFillsTheWholeKeyWithItsBlueFrameOnTheEdgesOfTheKey

	"The icon is a red square with a blue frame one pixel wide on its edges. Drawn at the 144 by 144 of the key, its frame falls on 0@0 and 143@143; drawn at any other extent, those pixels would be red or transparent."

	| drawing |

	StreamDeckSquareIconWithBlueFrame new sendToStreamDeckAs: #icon.

	drawing := self pictureIn: (self responseToDisplaying: 'icon') content.

	self assert: (drawing colorAt: 0@0) equals: Color blue.
	self assert: (drawing colorAt: 143@143) equals: Color blue! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
testARegisteredMorphWiderThanTallIsDrawnReducedProportionallyToFitTheKeyWholeAndCenteredWithItsBlueBottomRightCornerOnTheKey

	"The 1200 by 600 box, more than four times as wide as the key, its blue corner beyond that, is drawn 144 by 72, vertically centered from row 36, so its blue 100 by 100 corner falls between 132@96 and 144@108."

	| box corner drawing |

	box := BorderedBoxMorph new.
	box morphExtent: 1200@600; color: Color red; borderWidth: 0.
	corner := BorderedBoxMorph new.
	corner morphExtent: 100@100; color: Color blue; borderWidth: 0.
	box addMorph: corner.
	corner morphPosition: 1100@500.
	box sendToStreamDeckAs: #box.

	drawing := self pictureIn: (self responseToDisplaying: 'box') content.

	self assert: (drawing colorAt: 138@102) equals: Color blue! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 15/Dec/2026, 12:00:00 pm (UTC)'!
testARegisteredMorphTallerThanWideIsDrawnReducedProportionallyToFitTheKeyWholeAndCenteredWithItsBlueBottomRightCornerOnTheKey

	"The 600 by 1200 box is drawn 72 by 144, horizontally centered from column 36, so its blue 100 by 100 bottom right corner falls between 96@132 and 108@144."

	| box corner drawing |

	box := BorderedBoxMorph new.
	box morphExtent: 600@1200; color: Color red; borderWidth: 0.
	corner := BorderedBoxMorph new.
	corner morphExtent: 100@100; color: Color blue; borderWidth: 0.
	box addMorph: corner.
	corner morphPosition: 500@1100.
	box sendToStreamDeckAs: #box.

	drawing := self pictureIn: (self responseToDisplaying: 'box') content.

	self assert: (drawing colorAt: 102@138) equals: Color blue! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
testAnObjectThatIsNotAMorphIsAnsweredWithoutADrawing

	| response |

	3 sendToStreamDeckAs: #three.

	response := self responseToDisplaying: 'three'.

	self assert: response code equals: 204.
	self assert: response content isEmpty! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:26 pm (UTC)'!
testCodeSentByStreamDeckCanUseAnObjectSentToStreamDeckByTheNameItWasSentAs

	3 sendToStreamDeckAs: #three.

	self assert: (self responseToEvaluating: 'three + 4') content equals: '7'! !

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

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 5/Dec/2026, 9:01:43 pm (UTC)'!
testCodeSentByStreamDeckThatFailsIsAnsweredWithItsErrorDescriptionWhenItsDebuggerIsAbandoned

	| responseToADivisionByZero responseToAnUnknownMessage |

	responseToADivisionByZero := self responseToEvaluating: '3 / 0'.
	responseToAnUnknownMessage := self responseToEvaluating: 'nil foo'.

	self assert: responseToADivisionByZero code equals: 500.
	self assert: responseToADivisionByZero content equals: 'ZeroDivide'.
	self assert: responseToAnUnknownMessage content equals: 'MessageNotUnderstood: UndefinedObject>>foo'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 9/Dec/2026, 9:16:22 pm (UTC)'!
testCodeSentByStreamDeckThatFailsIsAnsweredWithItsResultWhenProceededInItsDebugger

	| response |

	self startServerEvaluatingIn: (StreamDeckInstantUserInterfaceProcess proceedingInDebuggersWith: 7).

	response := self responseToEvaluating: '3 / 0'.

	self assert: response code equals: 200.
	self assert: response content equals: '7'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 9/Dec/2026, 7:46:34 pm (UTC)'!
testCodeSentByStreamDeckThatFailsOpensNoOtherDebuggerWhenItsDebuggerIsAbandonedAfterStreamDeckClosedTheConnection

	offlineWebServer
		postClosingTheConnectionBeforeTheAnswer: '3 / 0'
		to: '/evaluations'
		authorization: 'Bearer secret'.

	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #('ZeroDivide')! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 9/Dec/2026, 9:16:22 pm (UTC)'!
testCodeSentByStreamDeckThatFailsOpensNoOtherDebuggerWhenProceededInItsDebuggerAfterStreamDeckClosedTheConnection

	self startServerEvaluatingIn: (StreamDeckInstantUserInterfaceProcess proceedingInDebuggersWith: 7).

	offlineWebServer
		postClosingTheConnectionBeforeTheAnswer: '3 / 0'
		to: '/evaluations'
		authorization: 'Bearer secret'.

	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #('ZeroDivide')! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 5/Dec/2026, 10:18:54 pm (UTC)'!
testCodeSentByStreamDeckThatFailsOpensTheDebugger

	self responseToEvaluating: '3 / 0'.

	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #('ZeroDivide')! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 5/Dec/2026, 10:16:45 pm (UTC)'!
testCodeSentByStreamDeckThatHaltsIsAnsweredWithAnErrorDescribingTheHaltWhenItsDebuggerIsAbandoned

	| response |

	response := self responseToEvaluating: '1 halt'.

	self assert: response code equals: 500.
	self assert: response content equals: 'Halt'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 5/Dec/2026, 10:16:59 pm (UTC)'!
testCodeSentByStreamDeckThatWarnsIsAnsweredWithAnErrorDescribingTheWarningWhenItsDebuggerIsAbandoned

	| response |

	response := self responseToEvaluating: 'Warning signal: ''Careful'''.

	self assert: response code equals: 500.
	self assert: response content equals: 'Warning: Careful'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 5/Dec/2026, 10:18:54 pm (UTC)'!
testCodeSentByStreamDeckWithASyntaxErrorIsAnsweredWithItWithoutOpeningTheDebugger

	| response |

	response := self responseToEvaluating: '3 +'.

	self assert: response code equals: 500.
	self assert: response content equals: 'SyntaxErrorNotification: 3 +Argument expected ->'.
	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #()! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Oct/2026, 9:53:21 pm (UTC)'!
testCodeSentByStreamDeckWithAWrongTokenIsRejectedWithoutBeingEvaluated

	self assert: (self responseToEvaluating: 'Smalltalk at: #StreamDeckProbe put: true' authenticatingWith: 'wrong') code equals: 401.
	self assert: (self responseToEvaluating: 'Smalltalk includesKey: #StreamDeckProbe') content equals: 'false'! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 5/Dec/2026, 1:31:46 am (UTC)'!
testCodeThatUsesACapitalizedNameThatDoesNotExistIsAnsweredWithAnErrorWithoutOpeningTheDebuggerAndWithoutKeepingItInUndeclared

	| response |

	response := self responseToEvaluating: 'StreamDeckProbe new'.

	self assert: response code equals: 500.
	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #().
	self deny: (Undeclared includesKey: #StreamDeckProbe)! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 5/Dec/2026, 9:09:23 pm (UTC)'!
testCodeThatAssignsAnUnregisteredLowercaseNameRegistersIt

	| anotherWebServer |

	anotherWebServer := StreamDeckOfflineWebServer withoutServices.
	(StreamDeckServer
		atPort: 9998
		onInterface: #[127 0 0 1]
		authenticatingWith: 'secret'
		evaluatingIn: StreamDeckInstantUserInterfaceProcess abandoningDebuggers
		servingWith: anotherWebServer) start.

	self responseToEvaluating: 'five := 5'.

	self assert: (self responseToEvaluating: 'five + 1') content equals: '6'.
	self assert: (anotherWebServer post: 'five' to: '/evaluations' authorization: 'Bearer secret') code equals: 500! !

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

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
testRegisteringAnExistingVariableReplacesItsObject

	3 sendToStreamDeckAs: #number.
	10 sendToStreamDeckAs: #number.

	self assert: (self responseToEvaluating: 'number + 4') content equals: '14'! !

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

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 9:39:30 pm (UTC)'!
testTheBindingsOfStreamDeckAreListedAsUtf8

	| response |

	'Costo: 5 €' sendToStreamDeckAs: #price.

	response := self responseToListingBindings.

	self assert: response code equals: 200.
	self
		assert: ((Json readFrom: (UnicodeString fromUtf8Bytes: response content asByteArray) readStream) first at: 'description')
		equals: '''Costo: 5 €'''! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:26 pm (UTC)'!
testTheBindingsOfStreamDeckAreListedInAlphabeticalOrderByNameWithThePrintStringOfTheirObjectAsDescription

	| response |

	3 sendToStreamDeckAs: #three.
	'hola' sendToStreamDeckAs: #greeting.

	response := self responseToListingBindings.

	self assert: response code equals: 200.
	self
		assert: ((Json readFrom: response content readStream) collect: [ :variable | { variable at: 'name'. variable at: 'description' } ]) asArray
		equals: #(#('greeting' '''hola''') #('three' '3'))! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
testAnObjectRemovedFromStreamDeckIsNoLongerListedByAnyOfTheNamesItWasSentAsWhileTheOtherObjectsStayListed

	| greeting |

	greeting := 'hola'.
	greeting sendToStreamDeckAs: #greeting.
	greeting sendToStreamDeckAs: #salute.
	3 sendToStreamDeckAs: #three.

	greeting removeFromStreamDeck.

	self assert: self namesListedAsBindings equals: #('three')! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 14/Dec/2026, 12:00:00 pm (UTC)'!
testTheDrawingOfAKeyWhoseObjectWasRemovedFromStreamDeckIsRejectedWithoutOpeningTheDebuggerAndTheNameItWasSentAsIsNeitherListedNorDeclared

	| square response |

	square := BorderedBoxMorph new.
	square sendToStreamDeckAs: #square.
	square removeFromStreamDeck.

	response := self responseToDisplaying: 'square'.

	self assert: response code equals: 500.
	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #().
	self assert: self namesListedAsBindings equals: #().
	self deny: (Undeclared includesKey: #square)! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 14/Dec/2026, 12:00:00 pm (UTC)'!
testTheCodeOfAKeyThatUsesTheNameOfAnObjectRemovedFromStreamDeckIsRejectedWithoutOpeningTheDebuggerAndThatNameIsNeitherListedNorDeclared

	| square response |

	square := BorderedBoxMorph new.
	square sendToStreamDeckAs: #square.
	square removeFromStreamDeck.

	response := self responseToEvaluating: 'square rotateBy: 90 degreesToRadians'.

	self assert: response code equals: 500.
	self assert: (response content includesSubString: (StreamDeckParser unknownNameDescription: 'square')).
	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #().
	self assert: self namesListedAsBindings equals: #().
	self deny: (Undeclared includesKey: #square)! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
testTheDrawingOfAKeyRequestedWithAWrongTokenIsRejected

	BorderedBoxMorph new sendToStreamDeckAs: #clock.

	self assert: (self responseToDisplaying: 'clock' authenticatingWith: 'wrong') code equals: 401! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 10/Dec/2026, 2:02:28 am (UTC)'!
testTheDrawingOfAKeyWhoseObjectFailsToBeEvaluatedIsAnsweredWithTheErrorDescriptionWhenTheDebuggerIsAbandoned

	| response |

	response := self responseToDisplaying: '3 / 0'.

	self assert: response code equals: 500.
	self assert: response content equals: 'ZeroDivide'.
	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #('ZeroDivide')! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
testTheDrawingOfAKeyWhoseObjectFailsToDrawItselfIsAnsweredWithTheErrorDescriptionWhenTheDebuggerIsAbandoned

	| response |

	StreamDeckObjectThatDividesByZeroWhileDrawingItself new sendToStreamDeckAs: #clock.

	response := self responseToDisplaying: 'clock'.

	self assert: response code equals: 500.
	self assert: response content equals: 'ZeroDivide'.
	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #('ZeroDivide')! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 10/Dec/2026, 2:02:06 am (UTC)'!
testTheDrawingOfAKeyWhoseObjectIsWrittenWithASyntaxErrorIsAnsweredWithTheSyntaxErrorWithoutOpeningTheDebugger

	| response |

	response := self responseToDisplaying: '3 +'.

	self assert: response code equals: 500.
	self assert: response content equals: 'SyntaxErrorNotification: 3 +Argument expected ->'.
	self assert: userInterfaceProcess debuggedFailureDescriptions equals: #()! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
testTheDrawingOfARegisteredMorphIsAnsweredInASingleLine

	| clock response |

	clock := BorderedBoxMorph new.
	clock morphExtent: 60@40.
	clock sendToStreamDeckAs: #clock.

	response := self responseToDisplaying: 'clock'.

	self assert: (self pictureIn: response content) extent equals: 144@144.
	self deny: (response content anySatisfy: [ :character | character isLineSeparator ])! !

!StreamDeckServerTest methodsFor: 'tests' stamp: 'CAP 11/Dec/2026, 8:58:26 pm (UTC)'!
testTheListOfTheBindingsOfStreamDeckRequestedWithAWrongTokenIsRejected

	3 sendToStreamDeckAs: #three.

	self assert: (self responseToListingBindingsAuthenticatingWith: 'wrong') code equals: 401! !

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

!StreamDeckServerTest methodsFor: 'drawing' stamp: 'CAP 10/Dec/2026, 1:58:33 am (UTC)'!
pictureIn: aDataUrl

	"The Stream Deck takes the drawing of a key as a PNG in a data URL."

	| prefix |

	prefix := 'data:image/png;base64,'.
	self assert: (aDataUrl beginsWith: prefix).
	^PNGReadWriter formFromStream: (Base64MimeConverter mimeDecodeToBytes: (aDataUrl allButFirst: prefix size) readStream)! !

!StreamDeckServerTest methodsFor: 'drawing' stamp: 'CAP 10/Dec/2026, 1:58:33 am (UTC)'!
responseToDisplaying: anObjectSourceCode

	^self responseToDisplaying: anObjectSourceCode authenticatingWith: 'secret'! !

!StreamDeckServerTest methodsFor: 'drawing' stamp: 'CAP 10/Dec/2026, 1:58:33 am (UTC)'!
responseToDisplaying: anObjectSourceCode authenticatingWith: aToken

	^offlineWebServer
		post: anObjectSourceCode asUtf8Bytes asString
		to: '/displays'
		authorization: 'Bearer ', aToken! !

!StreamDeckServerTest methodsFor: 'variables' stamp: 'CAP 13/Dec/2026, 12:00:00 pm (UTC)'!
namesListedAsBindings

	^((Json readFrom: self responseToListingBindings content readStream) collect: [ :binding | binding at: 'name' ]) asArray! !

!StreamDeckServerTest methodsFor: 'variables' stamp: 'CAP 11/Dec/2026, 8:58:10 pm (UTC)'!
responseToListingBindings

	^self responseToListingBindingsAuthenticatingWith: 'secret'! !

!StreamDeckServerTest methodsFor: 'variables' stamp: 'CAP 11/Dec/2026, 8:58:26 pm (UTC)'!
responseToListingBindingsAuthenticatingWith: aToken

	^offlineWebServer
		post: ''
		to: '/bindings'
		authorization: 'Bearer ', aToken! !
