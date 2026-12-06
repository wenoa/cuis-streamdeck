import { describe, expect, it } from "vitest";
import { StreamDeckKeySettingsPanel } from "../../src/stream-deck/stream-deck-key-settings-panel";
import { FakePropertyInspector } from "./fake-property-inspector";

describe("StreamDeckKeySettingsPanel", () => {
  it("sends the default port under the name that ui/default-port.js reads", async () => {
    const propertyInspector = new FakePropertyInspector();

    await new StreamDeckKeySettingsPanel(propertyInspector).showDefaultPort(3000);

    expect(propertyInspector.lastMessage()).toEqual({ defaultPort: 3000 });
  });
});
