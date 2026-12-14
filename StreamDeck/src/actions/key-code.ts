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
  constructor(private object: ChosenObject, private source: string) {
  }

  async pressOn(key: KeyAction, cuis: Cuis) {
    const evaluation = await cuis.evaluate(this.source);

    await evaluation.showOn(key);
    await evaluation.whenSucceeded(() => this.object.showDrawingOn(key, cuis));
  }
}

// A key with a field left blank doesn't talk to Cuis.
export class IncompleteCode implements KeyCode {
  async pressOn(key: KeyAction) {
    await key.showAlert();
  }
}

// The object chosen for a Send Message key.
export interface ChosenObject {
  showDrawingOn(key: KeyAction, cuis: Cuis): Promise<void>;

  sending(source: string): KeyCode;
}

export class BoundObject implements ChosenObject {
  constructor(private name: string) {
  }

  async showDrawingOn(key: KeyAction, cuis: Cuis) {
    const drawing = await cuis.drawingOf(this.name);

    await drawing.showOn(key);
  }

  sending(source: string) {
    return new MessageToAnObject(this, source);
  }
}

export class NoObjectChosen implements ChosenObject {
  async showDrawingOn(key: KeyAction) {
    await new Icon().showOn(key);
  }

  sending() {
    return new IncompleteCode();
  }
}
