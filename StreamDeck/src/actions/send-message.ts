import { action, DidReceiveSettingsEvent, KeyAction, WillAppearEvent } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";
import { BoundObject, ChosenObject, IncompleteCode, NoObjectChosen } from "./key-code";
import { KeySettings } from "./key-settings";

type SendMessageSettings = KeySettings & {
  object?: string;
  message?: string;
};

@action({ UUID: "studio.wenoa.cuis.send-message" })
export class SendMessageAction extends CuisAction<SendMessageSettings> {
  override async onWillAppear({ action, payload }: WillAppearEvent<SendMessageSettings>) {
    await this.showObjectOn(action, payload.settings);
  }

  // The settings panel changed the settings of the key, maybe choosing another object.
  override async onDidReceiveSettings({ action, payload }: DidReceiveSettingsEvent<SendMessageSettings>) {
    await this.showObjectOn(action, payload.settings);
  }

  private async showObjectOn(action: WillAppearEvent<SendMessageSettings>["action"], settings: SendMessageSettings) {
    // The manifest only puts Send Message on keys, never on dials or infobars.
    await this.objectOf(settings).showDrawingOn(
      action as KeyAction<SendMessageSettings>,
      this.images.listeningOnThePortOf(settings),
    );
  }

  private objectOf({ object = "" }: SendMessageSettings): ChosenObject {
    if (object.trim() === "") {
      return new NoObjectChosen();
    }

    return new BoundObject(object);
  }

  protected source({ object, message }: SendMessageSettings) {
    return `${object} ${message}`;
  }

  protected override codeOf(settings: SendMessageSettings) {
    const { message = "" } = settings;

    if (message.trim() === "") {
      return new IncompleteCode();
    }

    return this.objectOf(settings).sending(this.source(settings));
  }
}
