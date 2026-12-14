import { Binding } from "./binding";

export interface KeySettingsPanel {
  showDefaultPort(portNumber: number): Promise<void>;

  showBindings(bindings: Binding[]): Promise<void>;
}
