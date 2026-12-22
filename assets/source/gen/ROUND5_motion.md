# Round 5: motion frames, props, island, four cards
Follow ART_BRIEF.md exactly. Do only the part you were given.

These are ANIMATION FRAMES of characters who already exist. For each one, open the existing pictures first and pass them to the image tool as references. The new frame must be instantly the same character: same costume, same colours, same head, same props, same drawn size, same canvas size, same line finish. Only the body moves. Whole figure in frame, feet on the same ground line, transparent background (or flat pure magenta), nothing cropped, no motion blur, no speed lines, no ground.

`windup` = the frame just BEFORE the blow. The whole weight is on the BACK foot, the body coils away from the target, the weapon, claw, limb or head is drawn far back or high up, cloth trails forward. It must read as "about to strike" from the silhouette alone and look clearly different from both the plain pose and the strike.
`recover` = the frame just AFTER the blow. The body is overextended past the target, weapon low and spent, one knee deep, cloth swung through to the front.

## Part A: heroes, props, island, cards (30)
Heroes FACE RIGHT. References: the hero's pictures in `assets/source/kit/art/` (04 orrin, 08 sela, 09 yew, 10 vesper) or `poses/maren_idle.png`, plus `poses/<hero>_strike.png`.
- `poses/<hero>_windup.png` and `poses/<hero>_recover.png` for orrin, sela, yew, vesper, maren (10).
  orrin: harpoon hauled back over the rear shoulder in both hands. sela: both glass blades crossed behind her far hip, shards fanned tight. yew: shears wide open, pulled back beside the ribs. vesper: orrery staff swung low behind her, cloak wrapped forward. maren: great forceps open, hoisted over the rear shoulder.
Props, each alone, transparent, 1024 px canvas, filling it, pointing RIGHT, matched to the hero's own object: `props/<name>.png` (14)
- harpoon: Orrin's barbed harpoon head and shaft, no hands, no rope
- shear_top, shear_bottom: the two separate halves of Yew's red-handled shears, blades to the right, drawn so that they pivot at the left end
- glass_blade: one long faceted turquoise glass shard blade
- glass_pane: one tall kite-shaped glass shard, upright
- orrery: Vesper's brass orrery seen from the front: nested rings, small planets, glowing centre
- star_dart: a sharp gold four-pointed star with a short tail to the left
- forceps_top, forceps_bottom: the two separate jaws of Maren's great dental forceps, jaws to the right, pivoting at the left end
- sun_tooth: one enormous ivory tooth with glowing orange roots, upright
- crab_claw: the tithe crab's big claw alone, open, reaching right (reference `assets/source/kit/art/05-tithe-crab.png`)
- lighthouse_beam: a broad cut-paper wedge of pale marigold light, narrow end at the left, torn edges
- crown_half_left, crown_half_right: a tall jagged gold sun crown broken cleanly in two
Island (2). Reference `scenes/hub.png`.
- `scenes/hub_b.png`: the SAME painting, same framing, horizon, colours and light, with ONE addition: a small crooked stone surgery with a red roof and a huge carved wooden tooth over the door, standing on the rocks at the far right between the observatory and the big rib bones, where the red flag is now. Move the flag onto the surgery roof. Everything else stays exactly where it is.
- `scenes/hub_ruin.png`: the same framing again, using hub_b as the reference, long abandoned: every building is a roofless shell or bare foundation stones in exactly the same position, no lit windows, no smoke, no flowers, the walled garden is dead sticks and broken wall, the observatory is an open stone ring, the jetty is broken posts, no boat, no flag, dull teal light on the buildings. Sky, mountains, sun, sea and rib bones unchanged.
Cards (4), opaque 1024x1024, `cards/<id>.png`. These replace pictures that look too much like their neighbours at 70 px. One big simple silhouette, a shape no other card has, flat quiet ground. Compare with `cards/moon_hook.png`, `cards/milk_tooth.png`.
- open_water: seen from straight above, one long pale bow wave sweeping sideways and tipping three tiny red boats, flat dark sea
- backwash: a huge hand made of foam dragging a line of black stones back down pale sand, turquoise and bone, no sun
- splinter: two crossed glass splinters stuck upright in a pale open palm, dark ground, no red disc
- pencil_point: a fat blue pencil standing vertically, its point pressed on the paper sky and a crack of gold light spreading from it, midnight ground

## Part B: bosses and elites, `enemies/<name>_windup.png` (25). They FACE LEFT.
References `enemies/<name>.png` and `enemies/<name>_strike.png` (if a `_r1c1` version of a file exists, use that one).
city_that_swims, dry_fleet, debt_collector, weather_seller, bride_of_thorns, glasshouse_wolf, unsent_letter, ink_tide, noon_regent, last_shadow, upside_down_king, mother_of_tides, first_hunger, longshore_judge, keel_eater, auctioneer, grandfather_winch, glassblower, granny_graft, postmistress, drowned_librarian, ninefold_lion, horizon_engine, sleepless, excavator

## Part C: `enemies/<name>_windup.png` (21). They FACE LEFT.
tithe_crab, net_widow, kelp_hound, ink_bailiff, splinter_ray, salt_giant, rope_mother, toll_gull, knife_monger, kite_eel, barrel_saint, moth_broker, stilt_walker, pocket_choir, glass_locust, bark_witch, shard_stag, pruner, fruit_thief, soot_moth, grave_hen

## Part D: `enemies/<name>_windup.png` (21). They FACE LEFT.
blot_toad, crane_knight, quill_boar, envelope_bat, reed_ferryman, wax_sentinel, wet_accountant, brass_mantis, starved_comet, gold_usher, dark_matron, page_of_suns, lens_bearer, matchbox_king, candle_thief, blind_cartographer, star_louse, moon_calf, well_keeper, coal_angel, lidless
References for C and D: `enemies/<name>.png` and `enemies/<name>_strike.png`.
