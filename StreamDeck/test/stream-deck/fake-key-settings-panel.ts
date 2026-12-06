import { KeySettingsPanel } from "../../src/cuis/key-settings-panel";

export class FakeKeySettingsPanel implements KeySettingsPanel {
  private defaultPort = 0;

  async showDefaultPort(portNumber: number) {
    this.defaultPort = portNumber;
  }

  shownDefaultPort() {
    return this.defaultPort;
  }
}
