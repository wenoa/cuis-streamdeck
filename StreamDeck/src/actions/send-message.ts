import { action, KeyAction, WillAppearEvent } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";
import { IncompleteCode, MessageToAnObject } from "./key-code";
import { KeySettings } from "./key-settings";

type SendMessageSettings = KeySettings & {
  object?: string;
  message?: string;
};

@action({ UUID: "studio.wenoa.cuis.send-message" })
export class SendMessageAction extends CuisAction<SendMessageSettings> {
  override async onWillAppear({ action, payload }: WillAppearEvent<SendMessageSettings>) {
    // The manifest only puts Send Message on keys, never on dials or infobars.
    await this.codeOf(payload.settings).showDrawingOn(
      action as KeyAction<SendMessageSettings>,
      this.images.listeningOnThePortOf(payload.settings),
    );
  }

  protected source({ object, message }: SendMessageSettings) {
    return `${object} ${message}`;
  }

  protected override codeOf(settings: SendMessageSettings) {
    const { object = "", message = "" } = settings;

    if (object.trim() === "" || message.trim() === "") {
      return new IncompleteCode();
    }

    return new MessageToAnObject(object, this.source(settings));
  }
}
