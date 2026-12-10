import { KeyDownEvent } from "@elgato/streamdeck";

// How Cuis draws an object on a key.
export interface Drawing {
  showOn(key: KeyDownEvent["action"]): Promise<void>;
}

export class Picture implements Drawing {
  constructor(private dataUrl: string) {
  }

  async showOn(key: KeyDownEvent["action"]) {
    await key.setImage(this.dataUrl);
  }
}

// Nothing was drawn: the key shows the icon of its action.
export class Icon implements Drawing {
  async showOn(key: KeyDownEvent["action"]) {
    await key.setImage();
  }
}
