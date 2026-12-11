# Display Filters

All original CLPA SLMP display filters remain available.

## Additional Fields

| Field | Description |
| --- | --- |
| `slmp.request_in` | Matched request frame number |
| `slmp.response_in` | Matched response frame number |
| `slmp.response_time` | Response time in seconds |
| `slmp.b.read_word` | Decoded word value |
| `slmp.b.read_bit` | Decoded bit value |

## Examples

Display all SLMP packets:

    slmp

Display matched responses:

    slmp.request_in

Display matched requests:

    slmp.response_in

Display responses taking longer than 100 ms:

    slmp.response_time > 0.1

Display responses containing a specific word value:

    slmp.b.read_word == 0x1234

Display responses containing an active bit:

    slmp.b.read_bit == 1
