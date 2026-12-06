import { JsonValue } from "@elgato/utils";

export interface PropertyInspector {
  sendToPropertyInspector(payload: JsonValue): Promise<void>;
}
