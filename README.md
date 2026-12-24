# Kupoof

When you finish a Trial of the Magians, Kupoof stops Silmaril and sends `//warp`.

Needs Silmaril and MyHome2 (or MyHome) loaded.

    //lua load kupoof

| Command | What it does |
|---|---|
| `//kupoof on` / `off` | Turn it on or off (on when loaded) |
| `//kupoof cancel` | Stay put this time |
| `//kupoof test` | Do it for real, without finishing a trial |
| `//kupoof status` | Show whether it is on |

It waits for combat to end (up to 15 seconds), then warps. If you haven't left
the zone after 40 seconds it tries again, up to 3 times.

If you work on two trials at once, it warps when the first one finishes.

Timings and the Silmaril command are at the top of `Kupoof.lua`.
