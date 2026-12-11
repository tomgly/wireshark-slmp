# Supported Protocols and Commands

## Frame Formats

| Frame format | Base decoding | Correlation | Response decoding |
| --- | --- | --- | --- |
| Binary ST | Yes | Yes | Yes |
| Binary MT | Yes | Yes | Yes |
| Binary EMT | Yes | No | No |
| Binary LMT | Yes | No | No |
| ASCII | Yes | No | No |

Base protocol decoding is provided by the original CLPA Rev05 dissector.

## Device Read

Command: `0x0401` (`Device::Read`).

| Subcommand | Data type |
| --- | --- |
| `0x0000` | Word |
| `0x0001` | Bit |
| `0x0002` | Word (extended device specification) |
| `0x0003` | Bit (extended device specification) |

Successful matched responses display individual values under the original
`resData` node.

## Default Ports

| Transport | Ports |
| --- | --- |
| TCP | 5010–5012, 61442 |
| UDP | 5000, 5005, 5010–5012, 45237–45239, 61440, 61443 |

Additional ports can be configured through Wireshark preferences.
UDP heuristic detection is disabled by default.

## Limitations

- Extended response decoding currently supports Device::Read only.
- Correlation requires complete binary ST or MT frames.
- Ambiguous or unmatched responses retain their original data.
- TCP stream reassembly is not implemented.
- Compatibility with the CC-Link IE TSN dissector has not been verified.
