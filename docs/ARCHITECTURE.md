# Architecture

Wireshark SLMP extends the original CLPA Rev05 dissector at runtime
without modifying its source files.

## Components

| File | Responsibility |
| --- | --- |
| `slmp_init.lua` | Plugin initialization and dependency loading |
| `slmp_commands.lua` | Command handler resolution |
| `slmp_correlation.lua` | Request-response tracking |
| `slmp_ports.lua` | Port registration and preferences |
| `slmp_response.lua` | Response decoding and additional fields |
| `bit32.lua` | Bitwise operation compatibility |

## Initialization

```mermaid
flowchart TD
    A[Wireshark] --> B[slmp_init.lua]
    B --> C[CLPA Rev05 dissector]
    B --> D[Command handlers]
    B --> E[Correlation]
    B --> F[Response decoding]
    B --> G[Port registration]
```

The official dissector is loaded in an isolated Lua environment.
Extensions are applied at runtime while preserving the original protocol
names, fields, and tree structure.

## Request-Response Correlation

Requests and responses are matched using:

- Transport protocol
- Source and destination addresses and ports
- SLMP routing information
- Serial number for MT frames

Ambiguous requests are excluded from correlation.
Tracking data is bounded and reset when Wireshark initializes the protocol.

## Response Decoding

For matched Device::Read responses, the request provides the device
count and data type required to interpret the response payload.

Decoded values are added to the original `resData` tree.
Unmatched, unsuccessful, or unsupported responses retain their original data.

## Dependencies

The following official CLPA files must be obtained separately:

- `SLMP_Rev05.lua`
- `SLMP_com_Rev05.lua`

No compilation or external package installation is required.
