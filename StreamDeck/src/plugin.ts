// Configuration point: it only wires the real collaborators, so no test exercises it.
/* v8 ignore file -- @preserve */
import streamDeck from "@elgato/streamdeck";
import { JsonValue } from "@elgato/utils";
import { homedir } from "node:os";
import { CuisActions } from "./actions/cuis-actions";
import { KeySettings } from "./actions/key-settings";
import { CuisDeckFile } from "./cuis/cuis-deck-file";
import { SystemHttp } from "./http/system-http";
import { StreamDeckKeySettingsPanel } from "./stream-deck/stream-deck-key-settings-panel";

const images = CuisDeckFile.inFolder(homedir()).images(new SystemHttp());

new CuisActions(images).forEach(action => streamDeck.actions.registerAction(action));

streamDeck.ui.onDidAppear(() => images.tellDefaultPortTo(new StreamDeckKeySettingsPanel(streamDeck.ui)));

// The Object selector of ui/send-message.html asks for the bindings of the image its key talks to.
streamDeck.ui.onSendToPlugin<JsonValue, KeySettings>(async ({ action }) =>
  images.listeningOnThePortOf(await action.getSettings()).tellBindingsTo(new StreamDeckKeySettingsPanel(streamDeck.ui)));

await streamDeck.connect();
