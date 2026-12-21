# 2 · Measure and print

Measure the dish's hollow with the supplied ruler before changing the parametric model, then verify clearance before printing the final tray and lid.

<sub>[1 Parts](01-parts.md) · **2 Print** · [3 Solder](03-solder.md) · [4 Firmware](04-firmware.md) · [5 App](05-app.md) · [6 Assemble](06-assemble.md) · [7 Tune](07-tune-and-test.md)</sub>

## 1. Print the measuring kit

From the repository root, render the ruler and gap gauge from `hardware/measure.scad`:

```sh
openscad -o hardware/stl/measure.stl hardware/measure.scad
```

Print `hardware/stl/measure.stl` flat. The long piece has an end-zero ruler: its left end is exactly 0 mm, so it can stand on the table or foot rim while you read the height. The stepped piece is a 2.0–7.0 mm gap gauge in 0.5 mm increments.

## 2. Measure the hollow

Put the dish on a flat table and remove anything that could support the insert. Take measurements in millimetres. Measure inside edges, not the outside of the foot.

1. **Opening length:** measure the long inside edge of the hollow at the rim.
2. **Opening width:** measure the short inside edge at the rim.
3. **Centre depth:** stand the ruler on the rim and read from the rim plane to the ceiling at the centre. A curved ceiling usually hangs lower here.
4. **End depth:** repeat near both short ends. Record both readings; use their average for `depth_end` unless one side is visibly different.
5. **Rim width:** measure from the opening edge to the outside edge of the foot rim. This affects how the dish sits around the insert.
6. **Rim gap (if any):** use the stepped gauge to measure the gap between the table and the underside of the rim. This is the `gap` value when the rim does not sit flush.
7. **Top thickness:** if you can access the top surface, measure the ceramic or glass over the sensor position. Keep this at approximately 8 mm or less for a useful magnetic-field margin.

The ruler is an aid, not a substitute for checking the actual sensor location. The field is strongest when the phone is centred over the TMAG5273 chip.

![Printed insert inside the dish](images/hardware-assembly.png)

![Lengthwise cutaway showing the hollow and insert](images/hardware-cutaway.png)

## 3. Set the dish parameters

Open `hardware/dock.scad`. The dish section near the top contains the values to update:

| Parameter | Set it to |
|---|---|
| `open_l` | Measured inside opening length |
| `open_w` | Measured inside opening width |
| `depth_mid` | Measured centre depth |
| `depth_end` | Average depth near the two short ends |
| `wall` | Measured rim width, or a slightly conservative value |
| `gap` | Measured underside-to-table gap; use `0` when the rim sits flush |
| `open_r` | Estimated corner radius of the opening |
| `fillet` | Estimated radius where the hollow wall curves into the ceiling |
| `clear` | Air gap around the insert; the default `5` mm leaves room for light to escape |

`tray_l` and `tray_w` are calculated from `open_l`, `open_w`, and `clear`; do not replace those derived expressions with fixed numbers. Leave the electronics and sensor dimensions at their defaults unless you are using a different module and have measured it.

For the reference dish, the starting values are `open_l = 160`, `open_w = 70`, `depth_mid = 31.5`, `depth_end = 34.5`, `wall = 14`, and `gap = 0`. Treat the corner radius and fillet as estimates and adjust them to match your dish.

![Tray viewed from above with parts in place](images/hardware-tray.png)

## 4. Check for clashes

Render the complete assembly and inspect the dish/insert relationship:

```sh
openscad -D 'part="assembly"' -o /tmp/dock-assembly.stl hardware/dock.scad
```

Then render the dedicated clash check:

```sh
openscad -D 'part="clash"' -o /tmp/dock-clash.stl hardware/dock.scad
```

`part="clash"` **must be empty**: it is the intersection of the modeled insert and dish foot. If it contains geometry, increase the relevant clearance or correct the dish measurements before printing. Do not ignore a clash just because the preview looks close; the sensor tower needs its designed ceramic clearance.

## 5. Optional fit test

Before committing to a full tray, export the thin footprint test:

```sh
openscad -D 'part="fit"' -o hardware/stl/fit.stl hardware/dock.scad
```

Print `fit.stl` and drop it into the hollow. It checks the tray outline and corner radius with very little filament. If it binds, rocks, or leaves no room for the light path, adjust the dish parameters and repeat the test.

## 6. Export the final parts

After the fit test and clash check pass, export the tray and lid:

```sh
openscad -D 'part="tray"' -o hardware/stl/tray.stl hardware/dock.scad
openscad -D 'part="lid"'  -o hardware/stl/lid.stl  hardware/dock.scad
```

The `lid` part includes the print orientation: its top face is down on the build plate. Preview each STL in your slicer and confirm that the sensor-tower opening is clear.

![Lid seated on the tray](images/hardware-lid.png)

## Print settings

| Setting | Value |
|---|---|
| Material | PLA |
| Nozzle | 0.4 mm |
| Layer height | 0.20 mm |
| Supports | None |
| Tray orientation | Flat floor on the build plate |
| Lid orientation | Top face down, as exported by `part="lid"` |
| Infill and walls | Use your printer's normal sturdy PLA profile; keep the walls watertight and the lid rigid |

After printing, dry-fit the tray, lid, board, light module, and sensor before soldering. The sensor chip sits in the tower under the ceramic; felt pads close the final small gap without requiring a reprint.

## Next

→ [Solder the electronics](03-solder.md)
