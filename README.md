# Wireshark SLMP

[![Release](https://img.shields.io/github/v/release/tomgly/wireshark-slmp?style=flat-square)](https://github.com/tomgly/wireshark-slmp/releases)
[![Wireshark](https://img.shields.io/badge/Wireshark-1679A7?style=flat-square&logo=wireshark&logoColor=white)](https://www.wireshark.org/)
[![Lua](https://img.shields.io/badge/Lua-000080?style=flat-square&logo=lua&logoColor=white)](https://www.lua.org/)
[![License](https://img.shields.io/github/license/tomgly/wireshark-slmp?style=flat-square)](LICENSE)

An unofficial extension for the CLPA SLMP Wireshark dissector, providing detailed device data decoding, request-response correlation, and configurable TCP/UDP ports.

## Features

- Detailed request and response data decoding.
- Request-response correlation and response time.
- Automatic decoding on TCP and UDP ports 5010–5012.
- Configurable ports and Decode As support.
- Optional UDP heuristic detection.
- Preserves the original SLMP dissector without source modifications.

## Requirements

- Wireshark with Lua support.
- CLPA CC-Link IE TSN Wireshark plugin (Rev05/E).

No compilation or additional software is required.

## Installation

1. Download and extract `wireshark-slmp.zip` from the [latest release](https://github.com/tomgly/wireshark-slmp/releases/latest).
2. Download the official Wireshark plugin (RevE) from the [CLPA website](https://www.cc-link.org/en/downloads/).
3. Copy `SLMP_Rev05.lua` and `SLMP_com_Rev05.lua` into the `wireshark-slmp` folder.
4. Place the files in your Wireshark directory as shown below.
5. Restart Wireshark.

Wireshark directories (Windows):

- Personal: `%APPDATA%\Wireshark`
- Global: `C:\Program Files\Wireshark`

> [!IMPORTANT]
> Install in only one of the above locations, not both.

```text
Wireshark/
├── plugins/
│   └── slmp_init.lua
└── wireshark-slmp/
    ├── SLMP_Rev05.lua
    ├── SLMP_com_Rev05.lua
    ├── bit32.lua
    ├── slmp_commands.lua
    ├── slmp_correlation.lua
    ├── slmp_ports.lua
    └── slmp_response.lua
```

For other platforms, check **Help > About Wireshark > Folders**.

Remove any previously installed SLMP dissector files to avoid conflicts.

## Configuration

Open **Edit > Preferences > Protocols > SLMP** to configure additional TCP/UDP ports and UDP heuristic detection.

## Documentation

- [Supported Protocols and Commands](https://github.com/tomgly/wireshark-slmp/blob/main/docs/SUPPORTED.md)
- [Display Filters](https://github.com/tomgly/wireshark-slmp/blob/main/docs/FILTERS.md)
- [Architecture](https://github.com/tomgly/wireshark-slmp/blob/main/docs/ARCHITECTURE.md)

## Credits

- [CC-Link Partner Association (CLPA)](https://www.cc-link.org/) — Original SLMP dissector.
- David Manura — bit32 library.

This project is not affiliated with or endorsed by CLPA. The official SLMP dissector files are not included.

## License

This project is licensed under the [MIT License](LICENSE).

Third-party components:
- [bit32](LICENSES/bit32.txt) — MIT License.
