export class Light {
  constructor(private state: "on" | "off") {}

  get label(): string {
    switch (this.state) {
      case "on":
        return "On"
      case "off":
        return "Off"
    }
  }
}
