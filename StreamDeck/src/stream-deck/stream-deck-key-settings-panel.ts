import { KeySettingsPanel } from "../cuis/key-settings-panel";
import { PropertyInspector } from "./property-inspector";

export class StreamDeckKeySettingsPanel implements KeySettingsPanel {
  constructor(private propertyInspector: PropertyInspector) {
  }

  async showDefaultPort(portNumber: number): Promise<void> {
    // ui/default-port.js reads the port under this same key.
    await this.propertyInspector.sendToPropertyInspector({ defaultPort: portNumber });
  }
}
