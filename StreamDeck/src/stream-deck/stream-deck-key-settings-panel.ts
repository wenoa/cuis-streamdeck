import { Binding } from "../cuis/binding";
import { KeySettingsPanel } from "../cuis/key-settings-panel";
import { PropertyInspector } from "./property-inspector";

export class StreamDeckKeySettingsPanel implements KeySettingsPanel {
  constructor(private propertyInspector: PropertyInspector) {
  }

  async showDefaultPort(portNumber: number): Promise<void> {
    // ui/default-port.js reads the port under this same key.
    await this.propertyInspector.sendToPropertyInspector({ defaultPort: portNumber });
  }

  async showBindings(bindings: Binding[]): Promise<void> {
    // The Object selector of ui/send-message.html asks for its items with this event, as sdpi-components data sources do.
    await this.propertyInspector.sendToPropertyInspector({
      event: "getBindings",
      items: bindings.map(({ name, description }) => ({
        label: `${name}: ${description}`,
        value: name,
      })),
    });
  }
}
