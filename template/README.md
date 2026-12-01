# {{APP_NAME}}

{{ONE_LINE_DESCRIPTION}}

> **Status:** In development. The first version isn't released yet.

## Get the app

Requires macOS 14 Sonoma or later.

- **Mac App Store:** A signed build with automatic updates, available as a paid download.
- **Build from source:** Free. Clone this repository and build it with Xcode. See [Build from source](#build-from-source).

## Build from source

Open `{{PROJECT}}.xcodeproj`, select the **{{PROJECT}}** scheme, and press **Run**.

Run all tests with **Product > Test** or:

```sh
xcodebuild test -project {{PROJECT}}.xcodeproj -scheme {{PROJECT}} -destination platform=macOS
```

## Feedback

Report bugs and request features in [GitHub Issues](https://github.com/{{REPO}}/issues). Ask setup questions in [GitHub Discussions](https://github.com/{{REPO}}/discussions). There is no email support.

## Documentation

- [User guide](docs/user-guide.md) · [Benutzerhandbuch](docs/benutzerhandbuch.md)
- [Roadmap](docs/roadmap.md)
- [Architecture decision records](docs/adr/)

## License

The source code is licensed under the [MIT License](LICENSE).

The name "{{APP_NAME}}" and the app icon are **not** covered by the MIT License. You may not use them to publish or distribute your own build of this app, for example in the Mac App Store.
