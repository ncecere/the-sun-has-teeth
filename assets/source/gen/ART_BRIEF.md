# Art generation brief for The Sun Has Teeth

Every image must look like it was cut by the same hand as the kit art in `assets/source/kit/art/`.
Look at these before generating: `01-cover.png`, `02-pilgrims.png`, `05-tithe-crab.png`, `06-card-art.png`, `07-leviathan.png`, and the stage for the region you are working on (`03`, `11`, `12`).
Pass the relevant kit images as reference inputs whenever the image tool accepts references.

## Style (use in every prompt)
An original dark nautical folktale seen as a limited-ink linocut crossed with hand-painted 2D game art. Petrol black ink #07191C, marigold #F7AC39 and vermilion #CF4026 light, pale bone cuts #FFE4B1, turquoise accents #65D5CB, deep sea #123C46. Strong tapered carved lines, selective paper texture, one unmistakable silhouette and a deliberate quiet space. Heavy ink outline.

## Hard rules
- NO BELLS. No bells, chimes, gongs, bell-shaped flowers, bell-shaped hats, lamps, jellyfish or buoys. This is the owner's absolute rule. Reject and regenerate anything that reads as one.
- No text, letters, numbers, glyphs, labels, logos, watermarks, signatures or UI frames.
- No photorealism, no 3D render look, no resemblance to existing game franchises.
- Nothing sexual or gory. Adults only. Costumes match the kit.

## Cut-out subjects (enemies, poses, relics)
- If the tool can output a real transparent background, use it. Otherwise ask for a perfectly flat, uniform pure magenta #FF00FF background with no shadow, no gradient, no ground and no glow spilling onto it. Do NOT key it yourself. Save the raw image. I do the keying.
- Whole subject inside the frame with a margin of about 5% on every side. Nothing cropped.
- No cast shadow or ground plane.

## Process
- Work through your list in order. One image per item. Save each finished image as PNG at exactly the path given, relative to the repo root.
- Open every result and look at it. If it breaks a hard rule, is cropped, or is off-style, regenerate it, at most twice, and keep the best.
- Only write files inside `assets/source/gen/`. Do not touch any other file, do not run git, do not install anything.
- Append one line per kept image to `assets/source/gen/<your folder>/PROMPTS.md` in the form `- file.png | the exact prompt used`. This feeds the provenance ledger.
- If image generation is unavailable or rate limited, stop and say exactly what error you got. Never substitute drawn, scripted or placeholder images.
