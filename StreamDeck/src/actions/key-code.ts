import { KeyDownEvent } from "@elgato/streamdeck";
import { Cuis } from "../cuis/cuis";
import { Icon } from "../cuis/drawing";

type KeyAction = KeyDownEvent["action"];

// What a key sends to Cuis when it is pressed.
export interface KeyCode {
  pressOn(key: KeyAction, cuis: Cuis): Promise<void>;
}

export class SmalltalkCode implements KeyCode {
  constructor(private source: string) {
  }

  async pressOn(key: KeyAction, cuis: Cuis) {
    const evaluation = await cuis.evaluate(this.source);

    await evaluation.showOn(key);
  }
}

// A message sent to an object that the key shows drawn after sending it.
export class MessageToAnObject implements KeyCode {
  constructor(private object: string, private source: string) {
  }

  async pressOn(key: KeyAction, cuis: Cuis) {
    const evaluation = await cuis.evaluate(this.source);

    await evaluation.showOn(key);
    await evaluation.whenSucceeded(() => this.showDrawingOn(key, cuis));
  }

  async showDrawingOn(key: KeyAction, cuis: Cuis) {
    const drawing = await cuis.drawingOf(this.object);

    await drawing.showOn(key);
  }
}

// A key with a field left blank doesn't talk to Cuis.
export class IncompleteCode implements KeyCode {
  async pressOn(key: KeyAction) {
    await key.showAlert();
  }

  async showDrawingOn(key: KeyAction) {
    await new Icon().showOn(key);
  }
}
