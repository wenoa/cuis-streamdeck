import { describe, expect, it } from "vitest";
import { SendMessageAction } from "../../src/actions/send-message";
import { WorkspaceAction } from "../../src/actions/workspace";
import { HttpCuisImages } from "../../src/cuis/http-cuis-images";
import { FakeHttp } from "../http/fake-http";
import { FakeKeyAction } from "../stream-deck/fake-key-action";
import { FakeKeySettingsPanel } from "../stream-deck/fake-key-settings-panel";

const clockPicture = "data:image/png;base64,iVBORw0KGgo=";

describe("HttpCuis", () => {
  it("pressing a key shows an alert when Cuis answers with a failure", async () => {
    const key = new FakeKeyAction();
    const workspace = new WorkspaceAction(new HttpCuisImages(2847, "secret", FakeHttp.answering(500)));

    await workspace.onKeyDown(key.pressed());

    expect(key.lastFeedback()).toBe("alert");
  });

  it("pressing a key doesn't show an alert when Cuis answers", async () => {
    const key = new FakeKeyAction();
    const workspace = new WorkspaceAction(new HttpCuisImages(2847, "secret", new FakeHttp()));

    await workspace.onKeyDown(key.pressed());

    expect(key.lastFeedback()).toBe("");
  });

  it("pressing a key sends its source to Cuis", async () => {
    const http = new FakeHttp();
    const workspace = new WorkspaceAction(new HttpCuisImages(2847, "secret", http));

    await workspace.onKeyDown(new FakeKeyAction().pressed());

    expect(http.lastRequest()).toEqual({
      url: "http://127.0.0.1:2847/evaluations",
      options: {
        method: "POST",
        body: "Workspace open",
        headers: { Authorization: "Bearer secret" },
      },
    });
  });

  it("a Send Message key that appears sends its request to Cuis authorized with the token of the connection", async () => {
    const http = new FakeHttp();
    const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", http));

    await sendMessage.onWillAppear(new FakeKeyAction({
      object: "clock",
      message: "turnRed",
    }).appeared());

    expect(http.lastRequest()).toMatchObject({
      options: {
        method: "POST",
        headers: { Authorization: "Bearer secret" },
      },
    });
  });

  it("a Send Message key that appears shows the drawing Cuis answers for its object", async () => {
    const key = new FakeKeyAction({
      object: "clock",
      message: "turnRed",
    });
    const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", FakeHttp.drawing(clockPicture)));

    await sendMessage.onWillAppear(key.appeared());

    expect(key.lastImage()).toBe(clockPicture);
  });

  it("a Send Message key that appears shows the icon of its action when its object doesn't draw itself", async () => {
    const key = new FakeKeyAction({
      object: "3",
      message: "factorial",
    });
    const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", FakeHttp.answering(204)));

    await sendMessage.onWillAppear(key.appeared());

    expect(key.lastImage()).toBe("icon");
  });

  it("a Send Message key that appears shows the icon of its action without an alert when its object fails to be evaluated", async () => {
    const key = new FakeKeyAction({
      object: "3 /",
      message: "factorial",
    });
    const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", FakeHttp.answering(500)));

    await sendMessage.onWillAppear(key.appeared());

    expect(key.lastImage()).toBe("icon");
    expect(key.lastFeedback()).toBe("");
  });

  it("pressing a Send Message key sends its message to its object and then asks Cuis for the drawing of the object", async () => {
    const http = new FakeHttp();
    const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", http));

    await sendMessage.onKeyDown(new FakeKeyAction({
      object: "clock",
      message: "turnRed",
    }).pressed());

    expect(http.sentRequests()).toEqual([
      {
        url: "http://127.0.0.1:2847/evaluations",
        body: "clock turnRed",
      },
      {
        url: "http://127.0.0.1:2847/displays",
        body: "clock",
      },
    ]);
  });

  it("the settings panel of a key shows the bindings of Stream Deck that Cuis lists, with their descriptions", async () => {
    const panel = new FakeKeySettingsPanel();
    const images = new HttpCuisImages(2847, "secret", FakeHttp.listing([
      {
        name: "clock",
        description: "a BorderedBoxMorph",
      },
      {
        name: "three",
        description: "3",
      },
    ]));

    await images.listeningOnThePortOf({ port: "2900" }).tellBindingsTo(panel);

    expect(panel.shownBindings()).toEqual([
      {
        name: "clock",
        description: "a BorderedBoxMorph",
      },
      {
        name: "three",
        description: "3",
      },
    ]);
  });

  it("the bindings of Stream Deck are asked to the Cuis image on the port of the key, with the token", async () => {
    const http = FakeHttp.listing([]);

    await new HttpCuisImages(2847, "secret", http).listeningOnThePortOf({ port: "2900" }).tellBindingsTo(new FakeKeySettingsPanel());

    expect(http.lastRequest()).toEqual({
      url: "http://127.0.0.1:2900/bindings",
      options: {
        method: "POST",
        body: "",
        headers: { Authorization: "Bearer secret" },
      },
    });
  });
});
