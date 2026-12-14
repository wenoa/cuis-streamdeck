import { Binding } from "../../src/cuis/binding";
import { KeySettingsPanel } from "../../src/cuis/key-settings-panel";

export class FakeKeySettingsPanel implements KeySettingsPanel {
  private defaultPort = 0;
  private bindings: Binding[] = [];

  async showDefaultPort(portNumber: number) {
    this.defaultPort = portNumber;
  }

  async showBindings(bindings: Binding[]) {
    this.bindings = bindings;
  }

  shownDefaultPort() {
    return this.defaultPort;
  }

  shownBindings() {
    return this.bindings;
  }
}
