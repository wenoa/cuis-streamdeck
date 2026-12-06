import { KeySettings } from "../actions/key-settings";
import { Http } from "../http/http";
import { Cuis } from "./cuis";
import { CuisImages } from "./cuis-images";
import { HttpCuis } from "./http-cuis";
import { KeySettingsPanel } from "./key-settings-panel";

export class HttpCuisImages implements CuisImages {
  constructor(private defaultPort: number, private token: string, private http: Http) {
  }

  // The Port field of a key is a text that is empty, or missing in keys created before it existed, when the key follows the default port.
  listeningOnThePortOf({ port }: KeySettings): Cuis {
    return new HttpCuis(port ? Number(port) : this.defaultPort, this.token, this.http);
  }

  async tellDefaultPortTo(panel: KeySettingsPanel): Promise<void> {
    await panel.showDefaultPort(this.defaultPort);
  }
}
