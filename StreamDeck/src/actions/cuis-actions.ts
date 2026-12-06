import { SingletonAction } from "@elgato/streamdeck";
import { CuisImages } from "../cuis/cuis-images";
import { BrowserAction } from "./browser";
import { ChangeSorterAction } from "./change-sorter";
import { DecreaseGuiSizeAction } from "./decrease-gui-size";
import { EvaluateAction } from "./evaluate";
import { FullScreenOffAction } from "./full-screen-off";
import { FullScreenOnAction } from "./full-screen-on";
import { IncreaseGuiSizeAction } from "./increase-gui-size";
import { InstalledPackagesAction } from "./installed-packages";
import { MessageNamesAction } from "./message-names";
import { ProcessBrowserAction } from "./process-browser";
import { QuitWithoutSavingAction } from "./quit-without-saving";
import { SaveImageAction } from "./save-image";
import { SaveImageAndQuitAction } from "./save-image-and-quit";
import { SaveImageAsAction } from "./save-image-as";
import { SendMessageAction } from "./send-message";
import { SetCodeAuthorAction } from "./set-code-author";
import { TestRunnerAction } from "./test-runner";
import { TextEditorAction } from "./text-editor";
import { TranscriptAction } from "./transcript";
import { WorkspaceAction } from "./workspace";

export class CuisActions {
  constructor(private images: CuisImages) {
  }

  forEach(closure: (action: SingletonAction) => void) {
    [
      new BrowserAction(this.images),
      new WorkspaceAction(this.images),
      new TextEditorAction(this.images),
      new MessageNamesAction(this.images),
      new TranscriptAction(this.images),
      new TestRunnerAction(this.images),
      new ProcessBrowserAction(this.images),
      new ChangeSorterAction(this.images),
      new InstalledPackagesAction(this.images),
      new IncreaseGuiSizeAction(this.images),
      new DecreaseGuiSizeAction(this.images),
      new FullScreenOnAction(this.images),
      new FullScreenOffAction(this.images),
      new SetCodeAuthorAction(this.images),
      new SaveImageAction(this.images),
      new SaveImageAsAction(this.images),
      new SaveImageAndQuitAction(this.images),
      new QuitWithoutSavingAction(this.images),
      new EvaluateAction(this.images),
      new SendMessageAction(this.images),
    ].forEach(closure);
  }
}
