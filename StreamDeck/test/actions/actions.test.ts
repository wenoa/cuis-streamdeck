import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { CuisDeckFile } from "../../src/cuis/cuis-deck-file";
import { FakeCuis } from "../cuis/fake-cuis";
import { TemporaryDirectory } from "../cuis/temporary-directory";
import { UnreachableCuis } from "../cuis/unreachable-cuis";
import { FakeHttp } from "../http/fake-http";
import { FakeKeyAction } from "../stream-deck/fake-key-action";
import { actionEvaluations } from "./action-evaluations";

describe.each(actionEvaluations)("$name", ({ actionClass, settings, source }) => {
  let directory: TemporaryDirectory;

  beforeEach(() => {
    directory = new TemporaryDirectory();
  });

  afterEach(() => {
    directory.remove();
  });

  it(`pressing it asks Cuis to evaluate ${source}`, async () => {
    const cuis = new FakeCuis();
    const action = new actionClass(cuis);

    await action.onKeyDown(new FakeKeyAction(settings).pressed());

    expect(cuis.lastEvaluation()).toBe(source);
  });

  it("pressing it shows an alert when Cuis is unreachable", async () => {
    const key = new FakeKeyAction(settings);
    const action = new actionClass(new UnreachableCuis());

    await action.onKeyDown(key.pressed());

    expect(key.lastFeedback()).toBe("alert");
  });

  it("pressing it doesn't show an alert when Cuis evaluates it", async () => {
    const key = new FakeKeyAction(settings);
    const action = new actionClass(new FakeCuis());

    await action.onKeyDown(key.pressed());

    expect(key.lastFeedback()).toBe("");
  });

  it("pressing a key that has its own port reaches the Cuis image listening on that port instead of the port of .cuisdeck.json", async () => {
    directory.storeSettings(3000, "file-secret");
    const http = new FakeHttp();
    const action = new actionClass(CuisDeckFile.inFolder(directory.path).images(http));

    await action.onKeyDown(new FakeKeyAction({
      ...settings,
      port: "2848",
    }).pressed());

    expect(http.lastRequest()).toMatchObject({ url: "http://127.0.0.1:2848/evaluations" });
  });

  it("pressing a key whose port was never set reaches the Cuis image listening on the port of .cuisdeck.json", async () => {
    directory.storeSettings(3000, "file-secret");
    const http = new FakeHttp();
    const action = new actionClass(CuisDeckFile.inFolder(directory.path).images(http));

    await action.onKeyDown(new FakeKeyAction(settings).pressed());

    expect(http.lastRequest()).toMatchObject({ url: "http://127.0.0.1:3000/evaluations" });
  });

  it("pressing a key whose port was emptied reaches the Cuis image listening on the port of .cuisdeck.json", async () => {
    directory.storeSettings(3000, "file-secret");
    const http = new FakeHttp();
    const action = new actionClass(CuisDeckFile.inFolder(directory.path).images(http));

    await action.onKeyDown(new FakeKeyAction({
      ...settings,
      port: "",
    }).pressed());

    expect(http.lastRequest()).toMatchObject({ url: "http://127.0.0.1:3000/evaluations" });
  });
});
