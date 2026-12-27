-- THOR: GOD OF THUNDER
--
-- Its own mod now (it used to live inside Compound V). One key, END; the rest is the game's own
-- controls (aim, fire / punch, jump, sprint).
--
--   HOLD END (a second)   the summoning: arms to the sky, the storm rolls in for real (thunderstorm
--                         weather + wind), you launch, black, and you land on "THUNDER".
--   You land with MJOLNIR in your hand (the Sledgehammer, VISE::_GIVE_ITEM_TO_PED) and it stays
--   there: guns are locked away while you're Thor.
--
--   Everything follows what the HAMMER actually does in the game, not which button you pressed:
--     HIT (the game's melee, R)   lightning ONLY at the moment the swing lands on someone /
--                                 something, and it's a small one. A swing at the air is a swing.
--     THROW (the game's throw)    the real hammer flies, chains through nearby enemies, then
--                                 comes back into your hand when no further target is available.
--                                 A tap fires fast. Full charge takes 0.85 s. The longer you HOLD the
--                                 click first, the faster and further it goes and the harder it hits.
--     HOLD AIM (right click)      you raise the hammer to the sky: hold... BOOM where you look.
--     JUMP + HOLD SPACE           fly (SHIFT = boost). Let go = hover. No parachute, no skydive,
--                                 no ragdoll: you are held in a pose and moved, so the game's
--                                 falling never starts.
--                                 Lightning holds you up, and only for so long (the meter):
--                                 when it runs out you come down. It refills on the ground.
--     CLICK / R in the air        look at the ground and you CHARGE into that spot: boom.
--     TAP SPACE in the air        drop straight down: boom.
--     HOLD CLICK on the ground    he whirls the hammer round over his head while the throw charges.
--                                 Thrown at 60% or more it goes from one person to the next (up to 4).
--     THROW AT THE SKY            hurl it upward: a devastating blast wrecks everything around Thor
--                                 (radius, target count and damage all scale with the power meter).
--     AIM + HOLD CLICK            the beam: lightning pours out of the hammer for as long as it lasts.
--     TAP END                     STORM OF ASGARD (20 s cooldown): everyone goes up, then the sky falls.
--     R3                          DIVINE BURST: a circular electrical shockwave around Thor.
--     B                           CHAOS OF ASGARD: every NPC nearby turns on the others (80 m).
--     Y                           CAPTURE BOLT: lightning handcuffs every nearby NPC and levitates them 2 m (100 m).
--     D-PAD LEFT                  lightning teleport to the active GPS waypoint.
--     PAGE UP                     the Thor keys panel: every move + live cooldowns (toggle).
--     PAGE DOWN                   the menu: every key (change any of them), every setting.
--     THUNDER POWER bar           every 10 % = +10 % to everything; at 100 %: 60 s SUPER CHARGE
--                                 (bar locked, everything x2.25, NPCs/vehicles/animals electrocuted).
--                                 The weather follows the bar: sun -> wind -> fog -> rain -> thunder.
--   He locks on to whoever is closest to where you look: bolts, the beam, throws, dives and the
--   hammer combo (3 hits, the third is a leap into the ground) all go to them.
--   Voice lines: scripts/sounds/voice_*.wav (summon, arrive, flight, storm, finish, leave). A file
--   that isn't there is simply not said.
--     HOLD END                    let the thunder go (weather back to normal, guns come back).
--   Immortal, no ragdoll, faster on foot, blue lightning on your hands.

local ID = "thor"
local ROT_ORDER_ZYX = 2
local EXP_GRENADE = 0 -- 1.0.2.1 eExplosionTag: 0 = grenade
local TWO_PI = math.pi * 2

local FONT = vise.ui.load_font("fonts/bahnschrift.ttf", 22)
local FONT_BIG = vise.ui.load_font("fonts/bahnschrift.ttf", 44)

-- ---------------------------------------------------------------- tuning
local THOR_DROP = 8.0 -- "THUNDER" in sounds/thunder.wav
local THOR_LAUNCH = 6.8
local THOR_FADE_OUT, THOR_BLACK, THOR_FADE_IN = 7.2, 7.55, 7.85
local THOR_HOLD = 0.9 -- seconds of END to summon / let go
local TAP_MAX = 0.35 -- END shorter than this = Storm of Asgard

local FLY_MIN, FLY_MAX, FLY_BOOST = 18.0, 260.0, 310.0
local FLY_RAMP = 40.0 -- m/s gained per second while flying
local BOOM_SPEED = 84.0 -- crossing this while boosting = sonic boom
local DIVE_SPEED = 110.0
local FALL_SLAM_HEIGHT = 9.0
local MOVE_RATE = 1.3

local CHARGE_SECONDS = 1.15
local BOLT_EVERY = 0.2
local AIM_RANGE = 150.0

local PUNCH_EVERY = 0.35
local PUNCH_LAND = 0.15 -- seconds from button to fist landing
local COMBO_WINDOW = 1.15
local FLIGHT = true
local PITCH_SIGN = 1.0 -- entity pitch: + = nose up (same as the camera's); flip if you fly on your back
local SWING_FAST, SWING_STOP = 5.0, 2.2 -- hand speed (m/s, against the body): a swing, and it landing
local SWING_MAX = 0.6 -- no landing seen by then = judged at this point
local THROW_HOLD_MIN, THROW_HOLD_FULL = 0.12, 0.85 -- seconds of holding the click: where the extra power starts / is full
local THROW_BOOST = 1.65 -- extra multiplier from charge
local FLY_SECONDS = 38.0
local FLY_REFILL = 5.0
local FLY_MIN_START = 0.15 -- need at least this much meter to lift off
local LIFTOFF_SECONDS = 0.42 -- the electricity building around you at take-off
local TAP_SPACE = 0.22
local REACH = 4.5 -- a hammer hit throws what's this close in front of you
local PUSH = 30.0
local LIFT = 11.0
local CONTACT_REACH = 2.8 -- a hit only counts when someone / something is this close in front
local SMASH_AFTER = 0.3 -- holding the click longer than this starts winding up the throw
local SMASH_SECONDS = 0.9 -- ... and this much more is a full-power throw
local AUTO_BOLT_AFTER = 0.12 -- a full ring comes down by itself after this long
local RELEASE_MIN = 0.3 -- letting go of aim with at least this much charge still booms
local THROW_SPEED, THROW_SPEED_FULL = 62.0, 100.0
local THROW_RANGE, THROW_RANGE_FULL = 130.0, 260.0
local RETURN_SPEED = 85.0
local FLIGHT_SLAM_HEIGHT = 4.0 -- landing from lower than this is just a landing
local UNARMED = 0x5595784F

local ULT_COOLDOWN = 20.0
local ULT_STRIKES = 30
local ULT_SECONDS = 3.0

local WEATHER_THUNDER = 0xB677829F -- binary-verified JOAAT32 (VISE vise_helpers WEATHER_HASHES)
local STORM_WIND = 14.0

-- Effets visuels personnalisables de Thor
local EYE_GLOW_POWER = 2.8       -- Intensité lumineuse des yeux
local AURA_POWER = 1.0           -- Intensité de l'aura électrique
local AURA_RADIUS = 1.35         -- Rayon des lumières autour du corps
local AURA_ARC_EVERY = 0.16      -- Fréquence des arcs électriques (secondes)

local HAMMERS: { [number]: string } = {
    [0x027DF103] = "Sledgehammer",
    [0x92B24A47] = "Club Hammer",
    [0x72E7B75C] = "Mallet",
    [0xDFD9E0BA] = "Hammer",
    [0x3BB4EDF6] = "Claw Hammer",
    [0x573FE73A] = "Claw Hammer",
    [0xF59F9D17] = "Claw Hammer",
}
local MJOLNIR = 0x027DF103 -- the Sledgehammer

local THOR_ARMS_M = { 0x8774b13b, 0x4c633d07 } -- Menyoo catalog: Hands Up Tough (Male)
local THOR_ARMS_F = { 0x61338c76, 0x4c633d07 } -- Hands Up Tough (Female)
local HAND_R, HAND_L = 57005, 18905 -- SKEL_R_Hand / SKEL_L_Hand
local THOR_SOUNDS = {
    "sounds/thunder.wav",
    "scripts/sounds/thunder.wav",
}
local PAD_FIRE = { "B", "RT" }

-- ---------------------------------------------------------------- state
local mod_on = true
local clock = 0.0

local thor_t = -1.0 -- >= 0 while the summoning plays
local thor_on = false -- you ARE thunder
local thor_hold = 0.0
local end_was_down = false
local thor_anim: { number }? = nil
local thor_anim_ok = false
local thor_anim_check = 0.0
local thor_frozen = false
local thor_start = { 0.0, 0.0, 0.0 }
local thor_dir = { 0.0, 1.0 }
local thor_landed = false
local thor_strike_t = 0.0
local thor_flash_t = 0.0
local thor_ambient_t = 3.0
local sound_way: number? = nil
local hold_log_t = 0.0
local hint_left = 0.0
local title_left = 0.0
local title_text = "GOD OF THUNDER"

local storm_on = false
local move_rate_on = false
local told_state: boolean? = nil
local tell_t = 0.0

local flying = false
local fly_speed = FLY_MIN
local boomed = false
local was_flying = false
local was_airborne = false
local air_peak = 0.0
local diving = false
local dive_height = 0.0
local height_logged = false
local height_broken = false

local charge = 0.0
local bolt_cd = 0.0
local probe_broken = false

local punch_cd = 0.0
local punch_wait = -1.0 -- >= 0 while a punch is on its way
local punch_buf = 0.0 -- > 0 = a click waiting for the last swing to finish
local combo = 0
local combo_left = 0.0
local fling_left = -1.0
local fling_dir = { 0.0, 1.0 }
local fling_k = 1.0

local ult_cd = 0.0
local ult_left = -1.0
local ult_done = 0
local ult_center = { 0.0, 0.0, 0.0 }

local hammer_name: string? = nil
local hammer_t = 0.0
local hammer_broken = false
local hammer_last = -1
local can_thor = true -- fists or a hammer in hand (false = a gun got out)
local hammer_given = false -- the game took our give request
local lock_tries = 0
local lock_t = 0.0
local lock_logged = false
local gone_t = 0.0 -- how long the hammer has been out of your hand
local recall_fx = false
local press_t = -1.0 -- >= 0 while the click is held on the ground
local smash_charge = 0.0
local full_t = 0.0 -- how long the bolt ring has been full
local was_aiming = false
local aim_pt: { number }? = nil -- where the aim last pointed
local aim_fired = false -- this hold already boomed (so letting go doesn't boom again)

-- the real hammer after the game threw it
type Real = {
    ent: string?, t: number, has: boolean, lx: number, ly: number, lz: number,
    flew: boolean, prev: number, peak: number, find_t: number, power: number,
    seen: { [string]: boolean }, target: string?, hits: number, homing_age: number, target_contact: boolean,
}
local real: Real? = nil
local real_active = false
local real_begin = false -- the hammer just left your hand
local hand_ent: string? = nil -- the hammer object while it's in your hand
local litter: string? = nil -- the thrown one lying around (removed when it comes back)
local returning = { active = false, elapsed = 0.0, duration = 0.0, last = {0.0,0.0,0.0} }
local recall_from: { number }? = nil

-- held pose (arms to the sky): flight and the lightning call
local pose_anim: { number }? = nil
local pose_ok = false
local pose_check = 0.0
local pose_frozen = false

-- flight (you are frozen and moved, so the game never starts its falling / parachute)
local fly_pos = { 0.0, 0.0, 0.0 }
local fly_dir = { 0.0, 0.0, 1.0 }
local steering = { yaw = 0.0, bank = 0.0, elevation = 0.0 }
local fly_age = 0.0
local fly_logged = false
-- flight / pose bookkeeping kept in one table (Luau allows 200 locals per function, and the
-- top of this file is close to that)
local fx_state: any = {
    logged2 = false,
    ways = { "position + rotation", "position (keep flags on) + rotation", "position + heading only", "position and heading in one call", "position + rotation, clip played as movable" },
    way = nil, -- the way of moving you in flight that keeps the clip on (found in game, remembered)
    probe = 1, probe_t = 0.0, round = 0,
    bind_logs = 0, id_way = nil, fallback_logged = false, dict_logged = false,
}
do
    local w = vise.storage.get("fly_way")
    if type(w) == "number" and w >= 1 and w <= #fx_state.ways then
        fx_state.way = math.floor(w)
    end
end
-- what the menu changes (kept in the mod's storage)
fx_state.C = {
    keys = { summon = 0x23, storm = 0, strike = 0x52, throw = 0x01, aim = 0x02, fly = 0x20, boost = 0x10, menu = 0x22 },
    lock = true, power = 1.0, speed = 1.0, endless = false, colour = 1, voice = true, voice_vol = 1.0, vol = 1.0, music = true,
}
fx_state.C0 = table.clone(fx_state.C)
fx_state.C0.keys = table.clone(fx_state.C.keys)
do
    local saved: any = vise.storage.get("thor_menu")
    if type(saved) == "table" then
        for k, v in fx_state.C0 do
            if k ~= "keys" and type(saved[k]) == type(v) then
                fx_state.C[k] = saved[k]
            end
        end
        if type(saved.keys) == "table" then
            for k in fx_state.C0.keys do
                local v = saved.keys[k]
                if type(v) == "number" and v >= 0 and v < 256 then
                    fx_state.C.keys[k] = math.floor(v)
                end
            end
        end
    end
end
-- PAGE UP est réservé au panneau des touches : le menu bascule sur PAGE DOWN.
if fx_state.C.keys.menu == 0x21 then
    fx_state.C.keys.menu = 0x22
end
fx_state.COLOURS = {
    { "Blue", 0.30, 0.55, 1.00 }, { "Gold", 1.00, 0.62, 0.14 }, { "Red", 1.00, 0.16, 0.12 },
    { "Purple", 0.66, 0.26, 1.00 }, { "Green", 0.20, 1.00, 0.42 },
}
fx_state.tint = function(): any
    return fx_state.COLOURS[fx_state.C.colour] or fx_state.COLOURS[1]
end
-- keys are read here and nowhere else; while the menu is open Thor doesn't hear any of them
fx_state.K = { deaf = 0.0 }
fx_state.K.raw = function(vk: number, how: string): boolean
    if vk <= 0 then
        return false
    end
    local id: any = if vk == 0x20 then "SPACE" else vk
    local ok, d = pcall((vise.input :: any)[how], id)
    return ok and d == true
end
fx_state.K.down = function(name: string): boolean
    local vk = fx_state.C.keys[name]
    if fx_state.K.deaf > 0 then
        return false
    end
    local mapped_down = fx_state.K.raw(vk, "is_down")
        or (vk ~= 0x20 and fx_state.K.raw(vk, "is_key_down"))
    -- Garde-fou : END reste disponible même si une ancienne configuration stockée
    -- contient un raccourci de transformation invalide.
    if name == "summon" and vk ~= 0x23 then
        return mapped_down or fx_state.K.raw(0x23, "is_down")
            or fx_state.K.raw(0x23, "is_key_down")
    end
    return mapped_down
end
fx_state.K.hit = function(name: string): boolean
    if fx_state.K.deaf > 0 then
        return false
    end
    return fx_state.K.raw(fx_state.C.keys[name], "just_pressed")
end
fx_state.K.names = {
    [0x01] = "Left click", [0x02] = "Right click", [0x04] = "Middle click", [0x05] = "Mouse 4", [0x06] = "Mouse 5",
    [0x08] = "Backspace", [0x09] = "Tab", [0x10] = "Shift", [0x11] = "Ctrl", [0x12] = "Alt", [0x14] = "Caps Lock",
    [0x20] = "Space", [0x21] = "Page Up", [0x22] = "Page Down", [0x23] = "End", [0x24] = "Home", [0x25] = "Left",
    [0x26] = "Up", [0x27] = "Right", [0x28] = "Down", [0x2D] = "Insert", [0x2E] = "Delete", [0x6A] = "Num *",
    [0x6B] = "Num +", [0x6D] = "Num -", [0x6E] = "Num .", [0x6F] = "Num /", [0xBA] = ";", [0xBB] = "=", [0xBC] = ",",
    [0xBD] = "-", [0xBE] = ".", [0xBF] = "/", [0xC0] = "`", [0xDB] = "[", [0xDC] = "\\", [0xDD] = "]", [0xDE] = "'",
}
fx_state.K.name = function(action: string): string
    local vk = fx_state.C.keys[action]
    if vk == 0 then
        return "Tap " .. fx_state.K.name("summon")
    elseif (vk >= 0x30 and vk <= 0x39) or (vk >= 0x41 and vk <= 0x5A) then
        return string.char(vk)
    elseif vk >= 0x60 and vk <= 0x69 then
        return "Num " .. (vk - 0x60)
    elseif vk >= 0x70 and vk <= 0x87 then
        return "F" .. (vk - 0x6F)
    end
    return fx_state.K.names[vk] or string.format("Key %02X", vk)
end
local fly_energy = 1.0 -- 1 = full, 0 = the lightning lets go
-- Puissance accumulée au combat : elle alimente le champ de force électrique.
fx_state.power_meter = 0.0
fx_state.force_pulse_t = 0.0
fx_state.force_visual_t = 0.0
fx_state.divine_cd = 0.0
fx_state.teleport_cd = 0.0
fx_state.vortex_cd = 0.0
fx_state.vortex = { active = false, t = 0.0, dur = 1.35, arc_t = 0.0 }
fx_state.chaos_cd = 0.0
fx_state.super_t = 0.0
fx_state.super_zap_t = 0.0
fx_state.pw_mult = 1.0
-- Hashes meteo binaires verifies GTA VI 1.0.2.1 (vise_helpers WEATHER_HASHES)
fx_state.W = { sun = 0x47AE791A, wind = 0x35369828, fog = 0xD61BDE01, rain = 0x54A69840, thunder = 0xB677829F }
fx_state.weather_band = -1
fx_state.weather_t = 0.0
fx_state.keys_panel = true
fx_state.teleport = { active = false, x = 0.0, y = 0.0, z = 0.0, elapsed = 0.0, entity = nil :: string?, scene_started = false,
    phase = "load", sx = 0.0, sy = 0.0, sz = 0.0, gx = 0.0, gy = 0.0, gz = 0.0, arc = 0.0, dur = 1.0, tt = 0.0, trail = 0.0, lx = 0.0, ly = 0.0, lz = 0.0, hidden = false }
local fly_origin = { 0.0, 0.0, 0.0 } -- where you took off
local liftoff_t = 0.0
local hold_fx_t = 0.0
local dive_dir = { 0.0, 0.0, -1.0 }
local space_prev = false
local space_t = 0.0
local forced_down = false

-- how long the click was held before the hammer left your hand
local lmb_hold = 0.0
local last_hold = 0.0
local last_hold_at = -10.0

-- melee swing watcher
local swing_t = -1.0 -- >= 0 while a swing is being watched
local swing_armed = false
local swing_rel: { number }? = nil
local hammer_model: string? = nil -- the in-hand hammer's model key, read once
local model_t = 0.0
local car_blow_logged = false

-- slow motion is timed on the tick clock (VISE Luau has no os library) and always ended on reset
local function real_clock(): number
    return clock
end
local slow_until = -1.0
local slow_dirty = false

-- little scheduler: things that should land a beat later (chain jumps, flings)
local jobs: { { t: number, f: (string) -> () } } = {}
local function after(delay: number, f: (string) -> ())
    table.insert(jobs, { t = delay, f = f })
end

-- lightning arcs for the HUD, in world space; projected to the screen in the tick
local arcs: { { pts: { { number } }, left: number, life: number } } = {}
local hud_arcs: { { a: number, pts: { { number } } } } = {}

-- HUD (filled in the tick: natives can't run in the HUD callback)
local hud = {
    hands_ok = false, lx = 0.0, ly = 0.0, rx = 0.0, ry = 0.0, power = 0.0,
    bolt_ok = false, bx = 0.0, by = 0.0, tx = 0.0, ty = 0.0, charge = 0.0, smash = 0.0,
    fade = 0.0, flash = 0.0, hold = 0.0, hammer = false, ult = 0.0, speed = 0.0, diving = false,
    proj_ok = false, px = 0.0, py = 0.0, energy = 1.0, flying = false, beam = nil :: number?, force = 0.0,
}

-- ---------------------------------------------------------------- helpers
local function call(name: string, sig: string, ...): (boolean, ...any)
    return pcall(vise.native.call, name, sig, ...)
end

local function player_ped(): string?
    local ok, ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if not ok or not vise.native.handle_valid(ped) then
        return nil
    end
    return ped
end

local function objective_line(line: string, seconds: number)
    line = string.sub(string.gsub(line, "%c", " "), 1, 250)
    local words = buffer.create(#line + 1)
    buffer.writestring(words, 0, line)
    pcall(vise.native.call, "VISE::_SHOW_OBJECTIVE", "buf,i32->u32", words, math.clamp(math.floor(seconds * 1000), 2000, 60000))
end

local function joaat(s: string): number
    local h = 0
    s = string.lower(s)
    for i = 1, #s do
        h = bit32.band(h + string.byte(s, i), 0xFFFFFFFF)
        h = bit32.band(h + bit32.lshift(h, 10), 0xFFFFFFFF)
        h = bit32.bxor(h, bit32.rshift(h, 6))
    end
    h = bit32.band(h + bit32.lshift(h, 3), 0xFFFFFFFF)
    h = bit32.bxor(h, bit32.rshift(h, 11))
    h = bit32.band(h + bit32.lshift(h, 15), 0xFFFFFFFF)
    if h >= 0x80000000 then
        h -= 0x100000000
    end
    return h
end
local SHAKE_BIG = joaat("LARGE_EXPLOSION_SHAKE")
local SHAKE_SMALL = joaat("SMALL_EXPLOSION_SHAKE")

local function shake(big: boolean, amp: number)
    call("CAMERA::SHAKE_GAMEPLAY_CAM", "i32,f32->", if big then SHAKE_BIG else SHAKE_SMALL, math.min(0.24, amp * 0.16))
end

local function cam_forward(): (number, number, number, number)
    local ok, rx, _ry, rz = call("CAMERA::GET_GAMEPLAY_CAM_ROT", "i32->v3", ROT_ORDER_ZYX)
    if not ok then
        return 0.0, 1.0, 0.0, 0.0
    end
    local c = math.cos(rx)
    return -math.sin(rz) * c, math.cos(rz) * c, math.sin(rx), rz
end

local function pos_of(ent: string): (number?, number?, number?)
    local ok, x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ent, true)
    if not ok or type(x) ~= "number" then
        return nil, nil, nil
    end
    return x, y, z
end

local function explode(x: number, y: number, z: number, kind: number, scale: number, invisible: boolean, cam: number)
    call("FIRE::ADD_EXPLOSION", "v3,i32,f32,b,b,f32->", x, y, z, kind, scale, true, invisible, cam * 0.12)
end

local function to_screen(x: number, y: number, z: number): (number?, number?)
    local bx, by = buffer.create(8), buffer.create(8)
    local ok, on = call("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD", "v3,buf,buf->b", x, y, z, bx, by)
    if not ok or on ~= true then
        return nil, nil
    end
    return buffer.readf32(bx, 0), buffer.readf32(by, 0)
end

local function light(x: number, y: number, z: number, r: number, g: number, b: number, range: number, power: number)
    if fx_state.C.colour ~= 1 then
        local c = fx_state.tint()
        r, g, b = math.floor(255 * c[2]), math.floor(255 * c[3]), math.floor(255 * c[4])
    end
    call("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->", x, y, z, r, g, b, range, power)
end

local function strike(x: number, y: number, z: number)
    call("MISC::_FORCE_LIGHTNING_STRIKE_AT_COORDS", "v3->", x, y, z)
end

local function flash()
    call("MISC::FORCE_LIGHTNING_FLASH", "->")
end

-- Headings in this build are RADIANS (sending degrees is what spun you around).
local function heading_rad(yaw: number): number
    return yaw % TWO_PI
end

-- Menyoo's 0x90 PLAY_ENTITY_SCRIPTED_ANIM layout (the one that works in game)
local function play_anim(ped: string, dict: number, clip: number, loop: boolean)
    local p = buffer.create(0x90)
    buffer.writeu32(p, 0x08, dict)
    buffer.writeu32(p, 0x0C, clip)
    buffer.writef32(p, 0x10, 0.0)
    buffer.writef32(p, 0x14, 1.0)
    buffer.writef32(p, 0x18, 1.0)
    buffer.writef32(p, 0x20, 8.0)
    buffer.writef32(p, 0x24, 8.0)
    buffer.writei32(p, 0x28, -1)
    buffer.writeu32(p, 0x38, if loop then 1 else 0)
    buffer.writef32(p, 0x50, 8.0)
    call("TASK::PLAY_ENTITY_SCRIPTED_ANIM", "h,buf->", ped, p)
end

-- Everything near the player from the game's own lists (script-array layout: out[0] = array
-- pointer, u32 count at +0x08, 16-byte handles from +0x28).
local function nearby(native: string, sig: string, ped: string, ...): { string }
    local out = buffer.create(16)
    if not call(native, sig, ped, out, ...) then
        return {}
    end
    local addr = buffer.readu32(out, 4) * 4294967296 + buffer.readu32(out, 0)
    if addr == 0 then
        return {}
    end
    local head = vise.memory.read(addr, 0x28)
    if head == nil then
        return {}
    end
    local count = math.min(buffer.readu32(head, 0x08), 64)
    if count == 0 then
        return {}
    end
    local data = vise.memory.read(addr + 0x28, count * 16)
    if data == nil then
        return {}
    end
    local list = {}
    for i = 0, count - 1 do
        local h = buffer.readstring(data, i * 16, 16)
        if h ~= ped and vise.native.handle_valid(h) then
            table.insert(list, h)
        end
    end
    return list
end

type Target = { h: string, veh: boolean, x: number, y: number, z: number, d: number }

-- peds + cars around the player, each with its position and its distance to (x, y, z)
local function targets_near(ped: string, x: number, y: number, z: number, reach: number): { Target }
    local list: { Target } = {}
    local function add(handles: { string }, veh: boolean)
        for _, h in handles do
            local tx, ty, tz = pos_of(h)
            if tx ~= nil then
                local d = math.sqrt(((tx :: number) - x) ^ 2 + ((ty :: number) - y) ^ 2 + ((tz :: number) - z) ^ 2)
                if d < reach then
                    table.insert(list, { h = h, veh = veh, x = tx :: number, y = ty :: number, z = tz :: number, d = d })
                end
            end
        end
    end
    add(nearby("PED::GET_PED_NEARBY_PEDS", "h,buf,i32->", ped, -1), false)
    add(nearby("PED::GET_PED_NEARBY_VEHICLES", "h,buf->", ped), true)
    table.sort(list, function(a: Target, b: Target): boolean
        return a.d < b.d
    end)
    return list
end

local function push(h: string, fx: number, fy: number, fz: number)
    call("ENTITY::APPLY_FORCE_TO_ENTITY_CENTER_OF_MASS", "h,i32,v3,u64,b,b,b->", h, 1, fx, fy, fz, 0, false, true, true)
end

-- Never push a corpse: applying force to a dead ped crashes the game (its physics is gone).
-- Returns false when the push was skipped. (Kept on fx_state: the chunk is at its local limit.)
fx_state.push_alive = function(h: string, veh: boolean, fx: number, fy: number, fz: number): boolean
    if not veh then
        local ok, dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true)
        if ok and dead == true then
            return false
        end
    end
    push(h, fx, fy, fz)
    return true
end

local function power_gain(amount: number)
    if amount == amount and amount > 0 then
        fx_state.power_meter = math.clamp(fx_state.power_meter + amount, 0.0, 1.0)
    end
end

-- everyone within reach flies away from (x, y)
local function shockwave(ped: string, x: number, y: number, z: number, reach: number, force: number, lift: number): number
    local n = 0
    for _, t in targets_near(ped, x, y, z, reach) do
        local dx, dy = t.x - x, t.y - y
        local d = math.sqrt(dx * dx + dy * dy)
        if d > 0.1 then
            local fall = 1.0 - (d / reach) * 0.6
            if fx_state.push_alive(t.h, t.veh, dx / d * force * fall, dy / d * force * fall, lift * fall) then
                n += 1
            end
        end
    end
    if n > 0 then
        power_gain(0.03 + math.min(n, 8) * 0.009)
    end
    return n
end

-- Line-of-sight probe from a to b. Returns the hit point (or b when nothing is hit).
local function probe(ped: string, ax: number, ay: number, az: number, bx: number, by: number, bz: number): (number, number, number, boolean)
    if probe_broken then
        return bx, by, bz, false
    end
    local ok, h = call("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", ax, ay, az, bx, by, bz, 511, ped, 7)
    if not ok or type(h) ~= "number" then
        probe_broken = true
        vise.log("thor: LOS probe call failed (" .. tostring(h) .. "), bolts land at range")
        return bx, by, bz, false
    end
    local hit, pt, nrm, ent = buffer.create(16), buffer.create(32), buffer.create(32), buffer.create(32)
    local ok2, status = call("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->u32", h, hit, pt, nrm, ent, false)
    if not ok2 then
        probe_broken = true
        vise.log("thor: shape test result failed (" .. tostring(status) .. ")")
        return bx, by, bz, false
    end
    if buffer.readu32(hit, 0) == 0 then
        return bx, by, bz, false
    end
    -- the out vector is either packed (x,y,z at 0/4/8) or script-style (0/8/16): take whichever
    -- one actually sits on the ray
    local function off_ray(px: number, py: number, pz: number): number
        local dx, dy, dz = bx - ax, by - ay, bz - az
        local len2 = dx * dx + dy * dy + dz * dz
        local t = ((px - ax) * dx + (py - ay) * dy + (pz - az) * dz) / len2
        if t < -0.05 or t > 1.05 then
            return math.huge
        end
        local cx, cy, cz = ax + dx * t, ay + dy * t, az + dz * t
        return math.sqrt((px - cx) ^ 2 + (py - cy) ^ 2 + (pz - cz) ^ 2)
    end
    local p1x, p1y, p1z = buffer.readf32(pt, 0), buffer.readf32(pt, 4), buffer.readf32(pt, 8)
    local p2x, p2y, p2z = buffer.readf32(pt, 0), buffer.readf32(pt, 8), buffer.readf32(pt, 16)
    local d1, d2 = off_ray(p1x, p1y, p1z), off_ray(p2x, p2y, p2z)
    if d1 <= d2 and d1 < 2.0 then
        return p1x, p1y, p1z, true
    elseif d2 < 2.0 then
        return p2x, p2y, p2z, true
    end
    return bx, by, bz, false
end

local function hand(ped: string, tag: number, px: number, py: number, pz: number): (number, number, number)
    local ok, x, y, z = call("PED::GET_PED_BONE_COORDS", "h,i32,v3->v3", ped, tag, 0.0, 0.0, 0.0)
    if ok and type(x) == "number" and math.abs(x - px) < 1.5 and math.abs(y - py) < 1.5 and math.abs(z - pz) < 2.2 then
        return x, y, z
    end
    return px, py, pz + 0.9
end

-- controller triggers are analog: count them as held past halfway (button check, then the axis)
local function trigger_down(name: string): boolean
    if fx_state.K.deaf > 0 then
        return false
    end
    local ok, d = pcall(vise.input.pad_is_down, name)
    if ok and d == true then
        return true
    end
    for _, n in { name, if name == "LT" then "LEFT_TRIGGER" else "RIGHT_TRIGGER" } do
        local ok2, v = pcall(vise.input.pad_axis, n)
        if ok2 and type(v) == "number" and v > 0.45 then
            return true
        end
    end
    return false
end

local function pad_down(name: string): boolean
    if fx_state.K.deaf > 0 then
        return false
    end
    local ok, d = pcall(vise.input.pad_is_down, name)
    return ok and d == true
end

local function pad_hit(name: string): boolean
    if fx_state.K.deaf > 0 then
        return false
    end
    local ok, hit = pcall(vise.input.pad_just_pressed, name)
    return ok and hit == true
end

local function slowmo(scale: number, seconds: number)
    if call("MISC::SET_TIME_SCALE", "f32->", math.clamp(scale, 0.05, 1.0)) then
        slow_until = real_clock() + seconds
        slow_dirty = true
    end
end

local function slowmo_end()
    if slow_dirty then
        call("MISC::SET_TIME_SCALE", "f32->", 1.0)
        slow_dirty = false
    end
end

local function tell_state(force: boolean)
    local on = thor_t >= 0 or thor_on
    if force or told_state ~= on then
        told_state = on
        -- Compound V listens: it hands END over to this mod and pauses its own powers while you're Thor
        vise.events.emit("thor:state", { on = on })
    end
end

-- ---------------------------------------------------------------- the storm (real weather)
local function storm(on: boolean)
    if on == storm_on then
        return
    end
    storm_on = on
    if on then
        -- binary-verified 1.0.2.1 ABI: hash, 3 bools, blend seconds, 2 bools
        local ok = call("MISC::SET_WEATHER_TYPE", "u32,b,b,b,f32,b,b->", WEATHER_THUNDER, true, true, true, 6.0, false, false)
        call("MISC::SET_WIND_SPEED", "f32->", STORM_WIND)
        vise.log("thor: the storm rolls in (" .. tostring(ok) .. ")")
    else
        call("MISC::CLEAR_OVERRIDE_WEATHER", "->")
        call("MISC::CLEAR_WEATHER_TYPE_PERSIST", "->")
        call("MISC::_SET_WEATHER_TYPE_FROZEN", "b->", false)
        call("MISC::SET_WIND_SPEED", "f32->", -1.0) -- negative clears the override
        vise.log("thor: the storm clears")
    end
end

-- ---------------------------------------------------------------- immortal
local immortal_on = false
local immortal_t = 0.0
local function immortal(ped: string, on: boolean, dt: number)
    immortal_t -= dt
    if on == immortal_on and immortal_t > 0 then
        return
    end
    immortal_t = 0.5 -- re-applied twice a second in case the game resets it
    immortal_on = on
    call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", ped, on)
    call("ENTITY::SET_ENTITY_CAN_BE_DAMAGED", "h,b->", ped, not on)
    call("ENTITY::SET_ENTITY_PROOFS", "h,u32,b->", ped, if on then 0xFFFFFFFF else 0, false)
    call("PED::SET_PED_CAN_RAGDOLL", "h,b->", ped, not on)
    call("PED::SET_PED_CAN_RAGDOLL_FROM_PLAYER_IMPACT", "h,b->", ped, not on)
    if on then
        local ok, mx = call("ENTITY::GET_ENTITY_MAX_HEALTH", "h->i32", ped)
        if ok and type(mx) == "number" and mx > 0 then
            call("ENTITY::SET_ENTITY_HEALTH", "h,i32,h,b,b->", ped, mx, ped, false, false)
        end
    end
end

-- ---------------------------------------------------------------- cinematic camera
-- A script cam on the ground that watches you rocket up, then from a low angle you come down out
-- of the sky and land; eases back to your camera.
local CAM_SCRIPTED = 0x019286A9 -- DEFAULT_SCRIPTED_CAMERA
local thor_cam = -1
local thor_cam_left = -1.0 -- > 0 = hold the shot this long after landing, then ease back
local thor_cam_dead, thor_cam_dead_t = -1, 0.0
local function thor_cam_at(x: number, y: number, z: number, ped: string, fov: number)
    if thor_cam < 0 then
        local ok, c = call("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32", CAM_SCRIPTED, x, y, z, 0.0, 0.0, 0.0, fov, true, 2)
        if not ok or type(c) ~= "number" or c < 0 then
            vise.log("thor: cinematic camera didn't create (" .. tostring(c) .. ")")
            return
        end
        thor_cam = c
        call("CAMERA::SET_CAM_ACTIVE", "i32,b->", thor_cam, true)
        call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
    else
        call("CAMERA::SET_CAM_COORD", "i32,v3,b->", thor_cam, x, y, z, false)
        call("CAMERA::SET_CAM_FOV", "i32,f32->", thor_cam, fov)
    end
    call("CAMERA::POINT_CAM_AT_ENTITY", "i32,h,v3,b->", thor_cam, ped, 0.0, 0.0, 0.3, true)
end
local function thor_cam_off(ease: boolean)
    if thor_cam >= 0 then
        call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, ease, if ease then 900 else 0, true, false, 0)
        if ease then
            thor_cam_dead, thor_cam_dead_t = thor_cam, 1.2 -- destroyed once the ease-back is done
        else
            call("CAMERA::DESTROY_CAM", "i32,b->", thor_cam, false)
        end
        thor_cam = -1
    end
    thor_cam_left = -1
end
local function thor_cam_tick(dt: number)
    if thor_cam_left > 0 then
        thor_cam_left -= dt
        if thor_cam_left <= 0 then
            thor_cam_off(true)
        end
    end
    if thor_cam_dead >= 0 then
        thor_cam_dead_t -= dt
        if thor_cam_dead_t <= 0 then
            call("CAMERA::DESTROY_CAM", "i32,b->", thor_cam_dead, false)
            thor_cam_dead = -1
        end
    end
end

local function play_sound(): boolean
    local play = vise.audio and vise.audio.play
    if play == nil then
        return false
    end
    local order = if sound_way ~= nil then { THOR_SOUNDS[sound_way :: number] } else THOR_SOUNDS
    for i, path in order do
        local ok, played = pcall(play, path)
        if ok and played == true then
            if sound_way == nil then
                sound_way = i
                vise.log("thor: thunder track plays from " .. path)
            end
            return true
        end
    end
    vise.log("thor: couldn't play the thunder track (scripts\\sounds\\thunder.wav)")
    return false
end

-- The hammer's own sounds (scripts/sounds/hammer_throw.wav, hammer_recall.wav, hammer_catch.wav).
-- One throw = one cycle: THROW when it leaves the hand, RECALL when it starts back, CATCH when
-- it is in the hand again. They go through vise.audio.play_at, which plays next to what is
-- already playing; vise.audio.play would cut the thunder track off.
fx_state.S = { out = false, recalled = false, last = {}, way = nil, warned = {} }
fx_state.S.play = function(name: string)
    local S = fx_state.S
    if clock - (S.last[name] or -10.0) < 0.2 then
        return -- the same sound twice in one moment
    end
    S.last[name] = clock
    local at = vise.audio and (vise.audio :: any).play_at
    if type(at) ~= "function" then
        if not S.warned.api then
            S.warned.api = true
            vise.log("thor: this VISE can't layer sounds (no vise.audio.play_at), hammer sounds off")
        end
        return
    end
    local file = "hammer_" .. name .. ".wav"
    local paths = { "sounds/" .. file, "scripts/sounds/" .. file }
    local order = if S.way ~= nil then { paths[S.way] } else paths
    for i, path in order do
        local ok, id = pcall(at, path, 0.0, 0.0, 0.0, { volume = fx_state.C.vol })
        if ok and id ~= nil then
            if S.way == nil then
                S.way = i
                vise.log("thor: hammer sounds play from " .. path)
            end
            return
        end
    end
    if not S.warned[name] then
        S.warned[name] = true
        vise.log("thor: couldn't play scripts\\sounds\\" .. file)
    end
end
-- the hammer starts back toward you (once per throw)
fx_state.S.recall = function()
    local S = fx_state.S
    if S.out and not S.recalled then
        S.recalled = true
        S.play("recall")
    end
end

-- his voice (scripts/sounds/voice_*.wav). One line at a time, none of them too often.
fx_state.V = { last = {}, busy = -10.0, queue = nil, way = nil, missing = {}, length = { summon = 4.6, arrive = 2.8, flight = 4.2, storm = 2.7, finish = 1.9, leave = 2.4 } }
fx_state.V.now = function(name: string)
    local V = fx_state.V
    local at = vise.audio and (vise.audio :: any).play_at
    if type(at) ~= "function" or V.missing[name] then
        return
    end
    local file = "voice_" .. name .. ".wav"
    local paths = { "sounds/" .. file, "scripts/sounds/" .. file }
    for i, path in if V.way ~= nil then { paths[V.way] } else paths do
        local ok, id = pcall(at, path, 0.0, 0.0, 0.0, { volume = fx_state.C.voice_vol })
        if ok and id ~= nil then
            V.way = V.way or i
            V.last[name] = clock
            V.busy = clock + V.length[name]
            return
        end
    end
    V.missing[name] = true
    vise.log("thor: no voice line " .. file)
end
fx_state.V.say = function(name: string, every: number, wait: number?)
    local V = fx_state.V
    if not fx_state.C.voice or V.queue ~= nil or clock < V.busy or clock - (V.last[name] or -1000.0) < every then
        return
    end
    V.queue = { name = name, at = clock + (wait or 0.0) }
end
fx_state.V.tick = function()
    local V = fx_state.V
    if V.queue ~= nil and clock >= V.queue.at then
        local name = V.queue.name
        V.queue = nil
        V.now(name)
    end
end

-- ---------------------------------------------------------------- Mjolnir
-- Which weapon is in your hand: WEAPON::GET_SELECTED_PED_WEAPON reads the JOAAT32 of the selected
-- weapon straight off the ped's weapon component (0 = nothing). Any hammer counts as Mjolnir.
local function hammer_entity(ped: string): string?
    for _, point in { 0, 1 } do
        local ok, h = call("WEAPON::GET_CURRENT_PED_WEAPON_ENTITY_INDEX", "h,i32->h", ped, point)
        if ok and type(h) == "string" and vise.native.handle_valid(h) then
            return h
        end
    end
    return nil
end

local function equip(ped: string, weapon: number)
    -- binary-verified 1.0.2.1 ABI: ped, hash, forceInHand, attachPoint, 2 bools, i32
    call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", ped, weapon, true, 0, false, false, 0)
end

local function hammer_check(ped: string, dt: number)
    if hammer_broken then
        return
    end
    hammer_t -= dt
    if lock_t > 0 then
        lock_t -= dt
    end
    if hammer_t > 0 then
        return
    end
    hammer_t = if hammer_name ~= nil then 0.05 else 0.2
    local ok, w = call("WEAPON::GET_SELECTED_PED_WEAPON", "h->u32", ped)
    if not ok or type(w) ~= "number" then
        hammer_broken = true
        hammer_name = nil
        can_thor = true
        vise.log("thor: can't read the weapon in hand (" .. tostring(w) .. "), Mjolnir check off")
        return
    end
    if w < 0 then
        w += 0x100000000
    end
    if w ~= hammer_last then
        hammer_last = w
        local name = HAMMERS[w]
        vise.log(string.format("thor: weapon in hand 0x%08X%s", w, if name then " = MJOLNIR (" .. name .. ")" else ""))
        if name ~= nil and hammer_name == nil and thor_on then
            lock_tries = 0
            if fx_state.S.out then
                fx_state.S.out = false -- it is back in the hand: the catch
                fx_state.S.play("catch")
            end
        end
        if name == nil and hammer_name ~= nil and thor_on and w == 0 then
            real_begin = true -- it just left your hand: thrown (or dropped)
        end
        hammer_name = name
    end
    if hammer_name ~= nil then
        hand_ent = hammer_entity(ped) or hand_ent
    end
    can_thor = hammer_name ~= nil or w == 0 or w == UNARMED
    if hammer_name ~= nil or (can_thor and not hammer_given) then
        lock_tries = 0 -- the hand is where it should be: the next gun gets put away again
    end
    -- Thor doesn't use guns: a gun in hand gets put away again
    if thor_on and not can_thor and lock_t <= 0 and lock_tries < 6 then
        lock_t = 0.8
        lock_tries += 1
        if not lock_logged then
            lock_logged = true
            vise.log("thor: gun put away (WEAPON::SET_CURRENT_PED_WEAPON unarmed)")
        end
        equip(ped, UNARMED)
    end
    -- MJOLNIR COMES BACK: thrown, dropped or knocked out of your hand, a moment later it flies
    -- back into it (given again the swap-in way, the one that works in game)
    if thor_on and hammer_given and hammer_name == nil and can_thor and not real_active then
        gone_t += 0.2
        if gone_t >= 1.0 then
            gone_t = -1.0 -- next try in 2 s if it didn't take
            local ok, r = call("VISE::_GIVE_ITEM_TO_PED", "h,u32,i32,i32->i32", ped, MJOLNIR, 1, 1)
            vise.log("thor: Mjolnir called back -> " .. tostring(ok) .. " " .. tostring(r))
            fx_state.S.recall() -- only if it didn't already fly back along the arc
            recall_fx = true
            if litter ~= nil and vise.native.handle_valid(litter :: string) then
                vise.log("thor: removing the spent hammer object from the world")
                call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(litter :: string)) -- the one lying out there
            end
            litter = nil
        end
    else
        gone_t = 0.0
    end
end

-- Mjolnir = the game's own Sledgehammer, handed over by VISE::_GIVE_ITEM_TO_PED (VISE 0.9+).
-- First it goes into your inventory without touching what you carry and is drawn; if that
-- doesn't put it in your hand, it is given the swap-in way (what you held is dropped, not lost).
local function give_hammer(ped: string)
    hammer_given = false
    lock_tries = 0
    if hammer_name ~= nil then
        hammer_given = true -- already holding one
        return
    end
    -- fit 1 = swap it into the hand (what was there is dropped, not deleted): the way that works in game
    local ok, r = call("VISE::_GIVE_ITEM_TO_PED", "h,u32,i32,i32->i32", ped, MJOLNIR, 1, 1)
    vise.log("thor: Mjolnir asked for -> " .. tostring(ok) .. " " .. tostring(r))
    if not (ok and r == 1) then
        vise.log("thor: this VISE build can't hand out weapons; hold any hammer and it becomes Mjolnir")
        return
    end
    hammer_given = true -- from here the recall keeps it in your hand
end

local function power_k(): number
    return (if hammer_name ~= nil then 2.1 else 1.5) * fx_state.C.power * fx_state.pw_mult
end

-- ---------------------------------------------------------------- lightning
local function add_arc(pts: { { number } }, life: number)
    if #pts > 1 then
        table.insert(arcs, { pts = pts, left = life, life = life })
    end
end

-- Rafale divine : impulsion électrique distincte de l'impact au sol classique.
local function divine_burst(ped: string)
    local x, y, z = pos_of(ped)
    if x == nil then
        return
    end
    local px, py, pz = x :: number, y :: number, z :: number
    local k = power_k() / 1.5
    local radius = 15.0 * fx_state.pw_mult
    local affected = shockwave(ped, px, py, pz, radius, 58.0 * k, 25.0 * k)
    for i = 0, 7 do
        local a = i * (TWO_PI / 8)
        local ex, ey = px + math.cos(a) * radius, py + math.sin(a) * radius
        strike(ex, ey, pz)
        add_arc({ { px, py, pz + 0.8 }, { px + math.cos(a + 0.12) * radius * 0.48, py + math.sin(a + 0.12) * radius * 0.48, pz + 1.6 }, { ex, ey, pz } }, 0.24)
    end
    light(px, py, pz + 0.8, 150, 205, 255, 18.0, 180.0)
    flash()
    shake(true, 1.0)
    thor_flash_t = 0.28
    objective_line("DIVINE BURST", 2.0)
    vise.log(string.format("thor: DIVINE BURST affected %d targets", affected))
end

-- Le champ se déclenche automatiquement avec la jauge et repousse les entités proches.
local function force_field_tick(ped: string, dt: number)
    if fx_state.power_meter <= 0.005 then
        hud.force = 0.0
        return
    end
    fx_state.power_meter = math.max(0.0, fx_state.power_meter - dt * 0.006)
    fx_state.force_pulse_t -= dt
    local x, y, z = pos_of(ped)
    if x == nil then
        hud.force = fx_state.power_meter
        return
    end
    local px, py, pz = x :: number, y :: number, z :: number
    local player_vehicle: string? = nil
    local ok_in_vehicle, in_vehicle = call("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
    if ok_in_vehicle and in_vehicle == true then
        local ok_vehicle, vehicle = call("PED::GET_VEHICLE_PED_IS_IN", "h,b->h", ped, false)
        if ok_vehicle and type(vehicle) == "string" and vise.native.handle_valid(vehicle) then
            player_vehicle = vehicle
        end
    end
    local radius = 4.0 + fx_state.power_meter * 12.0
    if fx_state.force_pulse_t <= 0 then
        fx_state.force_pulse_t = 0.24
        local affected = 0
        for _, target in targets_near(ped, px, py, pz, radius) do
            local allow = target.h ~= player_vehicle
            if not target.veh then
                local ok_player, is_player = call("PED::IS_PED_A_PLAYER", "h->b", target.h)
                local ok_dead, is_dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", target.h, true)
                local ok_vehicle, in_vehicle = call("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", target.h, false)
                allow = not (ok_player and is_player == true)
                    and not (ok_dead and is_dead == true)
                    and not (ok_vehicle and in_vehicle == true)
            end
            if allow then
                local dx, dy = target.x - px, target.y - py
                local distance = math.max(0.1, math.sqrt(dx * dx + dy * dy))
                local falloff = math.clamp(1.0 - distance / radius, 0.15, 1.0)
                local strength = (16.0 + fx_state.power_meter * 66.0) * falloff
                push(target.h, dx / distance * strength, dy / distance * strength, (3.0 + fx_state.power_meter * 14.0) * falloff)
                affected += 1
            end
        end
        if affected > 0 then
            fx_state.power_meter = math.max(0.0, fx_state.power_meter - 0.002 - math.min(affected, 8) * 0.0015)
            -- visuel : seulement quand le champ repousse reellement quelque chose
            local ring_radius = 1.8 + fx_state.power_meter * 3.8
            for i = 0, 5 do
                local a = (i + clock * 1.7) * (TWO_PI / 6)
                local b = a + 0.75 + math.random() * 0.35
                local p1 = { px + math.cos(a) * ring_radius, py + math.sin(a) * ring_radius, pz + 0.45 + math.random() * 1.7 }
                local p2 = { px + math.cos(b) * ring_radius, py + math.sin(b) * ring_radius, pz + 0.45 + math.random() * 1.7 }
                add_arc({ p1, p2 }, 0.12)
            end
            light(px, py, pz + 0.8, 100, 175, 255, radius + 2.0, 12.0 + fx_state.power_meter * 55.0)
        end
    end
    hud.force = fx_state.power_meter
end

-- Surcharge divine : pendant la minute finale, tout ce qui vit autour de Thor
-- est électrocuté automatiquement (PNJ, voitures, hélicoptères, animaux).
fx_state.super_zap = function(ped: string, dt: number)
    fx_state.super_zap_t -= dt
    if fx_state.super_zap_t > 0 then
        return
    end
    fx_state.super_zap_t = 0.35
    local px, py, pz = pos_of(ped)
    if px == nil then
        return
    end
    px, py, pz = px :: number, py :: number, pz :: number
    -- la voiture de Thor est épargnée
    local safe_veh: string? = nil
    local ok_in, in_veh = call("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
    if ok_in and in_veh == true then
        local ok_v, veh = call("PED::GET_VEHICLE_PED_IS_IN", "h,b->h", ped, false)
        if ok_v and type(veh) == "string" and vise.native.handle_valid(veh) then
            safe_veh = veh
        end
    end
    local zapped = 0
    for _, t in targets_near(ped, px, py, pz, 75.0) do
        if zapped >= 10 then
            break
        end
        if t.h ~= safe_veh and vise.native.handle_valid(t.h) then
            if t.veh then
                strike(t.x, t.y, t.z + 0.5)
                explode(t.x, t.y, t.z + 0.3, EXP_GRENADE, 0.8, true, 0.2)
                zapped += 1
            else
                local ok_player, is_player = call("PED::IS_PED_A_PLAYER", "h->b", t.h)
                local ok_dead, is_dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", t.h, true)
                if not (ok_player and is_player == true) and not (ok_dead and is_dead == true) then
                    strike(t.x, t.y, t.z + 0.5)
                    explode(t.x, t.y, t.z + 0.3, EXP_GRENADE, 0.5, true, 0.15)
                    zapped += 1
                end
            end
        end
    end
    if zapped > 0 then
        light(px, py, pz + 1.0, 150, 200, 255, 60.0, 90.0)
    end
end

-- Météo passive : la jauge change le temps tous les 25 %, du beau temps (0 %)
-- a l'orage a eclair devastateur (100 %).
fx_state.weather_tick = function(dt: number)
    fx_state.weather_t -= dt
    local band
    if fx_state.super_t > 0 then
        band = 4
    else
        band = math.min(3, math.floor(fx_state.power_meter * 4))
    end
    if band == fx_state.weather_band and fx_state.weather_t > 0 then
        return
    end
    local changed = band ~= fx_state.weather_band
    fx_state.weather_band = band
    fx_state.weather_t = 5.0 -- reaffirmation toutes les 5 s : aucune météo parasite ne s'installe
    local W = fx_state.W
    local hash = W.sun
    if band == 1 then
        hash = W.wind
    elseif band == 2 then
        hash = W.fog
    elseif band == 3 then
        hash = W.rain
    elseif band >= 4 then
        hash = W.thunder
    end
    -- binary-verified 1.0.2.1 ABI: hash, 3 bools, blend seconds, 2 bools
    call("MISC::SET_WEATHER_TYPE", "u32,b,b,b,f32,b,b->", hash, true, true, true, 6.0, false, false)
    call("MISC::SET_WIND_SPEED", "f32->", if band == 4 then STORM_WIND else -1.0)
    if changed then
        local labels = { "BEAU TEMPS", "LE VENT SE LEVE", "LE BROUARD ENVAHIT LA BAIE", "LA PLUIE TOMBE", "L'ORAGE EST LA - ECLAIRS DEVASTATEURS !" }
        objective_line(labels[band + 1], 2.5)
        vise.log(string.format("thor: weather -> band %d", band))
    end
end

-- Éclair désarmant (touche Y) : un éclair NON mortel part du marteau vers tous
-- les PNJ dans les 100 m et leur retire leur arme (policiers y compris).
-- Repasses différées : certains PNJ ré-équiperont leur arme, on la remet à plat.
fx_state.disarm_sweep = function(ped: string, radius: number): number
    local px, py, pz = pos_of(ped)
    if px == nil then
        return 0
    end
    px, py, pz = px :: number, py :: number, pz :: number
    local n = 0
    for _, t in targets_near(ped, px, py, pz, radius) do
        if not t.veh and vise.native.handle_valid(t.h) then
            local ok_player, is_player = call("PED::IS_PED_A_PLAYER", "h->b", t.h)
            local ok_dead, is_dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", t.h, true)
            if not (ok_player and is_player == true) and not (ok_dead and is_dead == true) then
                call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", t.h, 0, true, 0, false, false, 0)
                n += 1
            end
        end
    end
    return n
end

fx_state.disarm_bolt = function(ped: string)
    local px, py, pz = pos_of(ped)
    if px == nil then
        return
    end
    px, py, pz = px :: number, py :: number, pz :: number
    local hx, hy, hz = hand(ped, HAND_R, px, py, pz)
    local disarmed = 0
    for _, t in targets_near(ped, px, py, pz, 100.0) do
        if disarmed >= 25 then break end
        if not t.veh and vise.native.handle_valid(t.h) then
            local ok_player, is_player = call("PED::IS_PED_A_PLAYER", "h->b", t.h)
            local ok_dead, is_dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", t.h, true)
            if not (ok_player and is_player == true) and not (ok_dead and is_dead == true) then
                add_arc({ { hx, hy, hz }, { t.x, t.y, t.z + 0.8 } }, 0.18)
                -- Capture : on souleve le PNJ de 2 m puis on le fige dans les airs.
                call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", t.h, t.x, t.y, t.z + 2.0, false, false, false, 0.0)
                call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", t.h, true)
                disarmed += 1
            end
        end
    end
    light(hx, hy, hz, 150, 205, 255, 20.0, 90.0)
    fx_state.S.play("beam")
    objective_line(string.format("CAPTURE Foudre ! %d PNJ menottes et levites a 2 m", disarmed), 2.5)
    vise.log(string.format("thor: capture bolt - %d peds levitated", disarmed))
    -- Repasses : la police ré-équipe souvent son arme dans la seconde.
    -- (capture figee : le gel tient dans la duree, pas de repasse necessaire)
end

-- Dévastation du lancer aérien : le marteau part dans le ciel et tout ce qui se
-- trouve autour de Thor est détruit. Rayon, nombre et puissance = jauge de pouvoir.
fx_state.air_blast = function(ped: string)
    local px, py, pz = pos_of(ped)
    if px == nil then
        return
    end
    px, py, pz = px :: number, py :: number, pz :: number
    local m = fx_state.power_meter
    local radius = 35.0 + 85.0 * m         -- 35 m à 0 %, 120 m à 100 %
    local max_n = math.floor(10 + 30 * m)  -- 10 à 40 cibles détruites
    local scale = 0.7 + 1.3 * m            -- taille des explosions par cible
    local killed, wrecked = 0, 0
    explode(px, py, pz + 1.0, EXP_GRENADE, 2.2 + 3.0 * m, false, 0.8)
    light(px, py, pz + 1.0, 200, 220, 255, radius * 0.6, 60.0)
    flash()
    shake(true, 1.2)
    thor_flash_t = 0.3
    for _, t in targets_near(ped, px, py, pz, radius) do
        if killed + wrecked >= max_n then
            break
        end
        if vise.native.handle_valid(t.h) then
            if t.veh then
                call("VEHICLE::EXPLODE_VEHICLE", "h,b,b,h->", t.h, true, false, ped)
                wrecked += 1
            else
                local ok_player, is_player = call("PED::IS_PED_A_PLAYER", "h->b", t.h)
                local ok_dead, is_dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", t.h, true)
                if not (ok_player and is_player == true) and not (ok_dead and is_dead == true) then
                    explode(t.x, t.y, t.z + 0.3, EXP_GRENADE, scale, true, 0.2)
                    killed += 1
                end
            end
        end
    end
    slowmo(0.5, 0.25)
    objective_line(string.format("DEVASTATION AERIENNE ! %d PNJ et %d vehicules detruits", killed, wrecked), 3.0)
    vise.log(string.format("thor: air blast - %d peds, %d vehicles destroyed (meter %.2f)", killed, wrecked, m))
end

-- Déclenche une téléportation différée : le jeu charge d'abord les collisions du repère.
local function teleport_start(ped: string)
    if fx_state.teleport.active or fx_state.teleport_cd > 0 then
        return
    end
    local ok_active, active = call("MAP::IS_WAYPOINT_ACTIVE", "->b")
    if not (ok_active and active == true) then
        objective_line("Aucun repere GPS actif.", 2.0)
        return
    end
    local ok_coords, x, y, z = call("MAP::_GET_WAYPOINT_COORDS", "->v3")
    if not ok_coords or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number"
        or x ~= x or y ~= y or z ~= z or math.abs(x) > 20000 or math.abs(y) > 20000 then
        objective_line("Coordonnees du repere indisponibles.", 2.0)
        return
    end
    local entity = ped
    local ok_vehicle, in_vehicle = call("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
    if ok_vehicle and in_vehicle == true then
        local ok_entity, vehicle = call("PED::GET_VEHICLE_PED_IS_IN", "h,b->h", ped, false)
        if ok_entity and type(vehicle) == "string" and vise.native.handle_valid(vehicle) then
            entity = vehicle
        end
    end
    fx_state.teleport.active = true
    fx_state.teleport.x, fx_state.teleport.y, fx_state.teleport.z = x, y, z
    fx_state.teleport.elapsed = 0.0
    fx_state.teleport.entity = entity
    fx_state.teleport.scene_started = false
    fx_state.teleport.phase = "load"
    fx_state.teleport.hidden = false
    -- Déplace temporairement le focus de streaming et précharge la zone du repère.
    call("STREAMING::SET_FOCUS_POS_AND_VEL", "v3,v3->", x, y, z, 0.0, 0.0, 0.0)
    local ok_scene, scene_started = call("STREAMING::NEW_LOAD_SCENE_START_SPHERE", "f32,f32,f32,f32,i32->b", x, y, z, 50.0, 1)
    fx_state.teleport.scene_started = ok_scene and scene_started == true
    call("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", x, y, z)
    objective_line("La foudre se rassemble au repere...", 2.0)
    vise.log(string.format("thor: waypoint teleport requested at %.1f, %.1f, %.1f (scene=%s)", x, y, z, tostring(fx_state.teleport.scene_started)))
end

local function teleport_tick(ped: string, dt: number)
    local t = fx_state.teleport
    if not t.active then
        return
    end
    t.elapsed += dt
    call("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", t.x, t.y, t.z)

    -- Phase 2: Thor est deja la foudre; il traverse les airs jusqu'au repere.
    if t.phase == "travel" then
        local entity = t.entity
        if entity == nil or not vise.native.handle_valid(entity) then
            t.active, t.entity, t.phase, t.hidden = false, nil, "load", false
            if t.scene_started then call("STREAMING::NEW_LOAD_SCENE_STOP", "->") end
            call("STREAMING::CLEAR_FOCUS", "->")
            t.scene_started = false
            fx_state.teleport_cd = 1.0
            objective_line("Teleportation annulee : entite invalide.", 2.0)
            vise.log("thor: lightning travel cancelled; entity invalid")
            return
        end
        t.tt += dt
        local p = math.clamp(t.tt / t.dur, 0.0, 1.0)
        local e = 1 - (1 - p) * (1 - p) -- depart violent, arrivee en douceur
        local x = t.sx + (t.gx - t.sx) * e
        local y = t.sy + (t.gy - t.sy) * e
        local z = t.sz + (t.gz - t.sz) * e + t.arc * 4 * p * (1 - p)
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", entity, x, y, z, false, false, false, 0.0)
        t.trail -= dt
        if t.trail <= 0 then
            t.trail = 0.04
            light(x, y, z + 0.6, 150, 205, 255, 9.0, 150.0)
            add_arc({ { t.lx, t.ly, t.lz }, { x, y, z + 0.6 } }, 0.16)
            t.lx, t.ly, t.lz = x, y, z + 0.6
        end
        if p < 1.0 then
            return
        end
        -- Arrivee : la foudre redevient Thor, sur le sol, sous un eclair venu du ciel.
        call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", entity, 0.0, 0.0, 0.0)
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", entity, t.gx, t.gy, t.gz, false, false, false, 0.0)
        call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", entity, false)
        call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", entity, true)
        t.hidden = false
        local a = math.random() * TWO_PI
        add_arc({ { t.gx + math.cos(a) * 9, t.gy + math.sin(a) * 9, t.gz + 10 }, { t.gx, t.gy, t.gz + 0.6 } }, 0.4)
        add_arc({ { t.gx, t.gy, t.gz + 80 }, { t.gx, t.gy, t.gz + 0.6 } }, 0.35)
        strike(t.gx, t.gy, t.gz)
        light(t.gx, t.gy, t.gz + 1.0, 170, 225, 255, 14.0, 230.0)
        flash()
        shake(true, 1.0)
        fx_state.S.play("beam")
        fx_state.teleport_blast(ped, t.gx, t.gy, t.gz)
        t.active, t.entity, t.phase = false, nil, "load"
        if t.scene_started then call("STREAMING::NEW_LOAD_SCENE_STOP", "->") end
        call("STREAMING::CLEAR_FOCUS", "->")
        t.scene_started = false
        fx_state.teleport_cd = 3.0
        objective_line("Teleportation par la foudre !", 2.0)
        vise.log(string.format("thor: lightning travel done: %.1f, %.1f, %.1f", t.gx, t.gy, t.gz))
        return
    end

    -- Phase 1 : le jeu charge le repere; on lit la vraie hauteur du sol.
    if t.scene_started then
        local ok_loaded, loaded = call("STREAMING::IS_NEW_LOAD_SCENE_LOADED", "->b")
        if not (ok_loaded and loaded == true) and fx_state.teleport.elapsed < 4.0 then
            return
        end
    elseif fx_state.teleport.elapsed < 1.2 then
        return
    end
    local out_gz = buffer.create(4)
    local out_gn = buffer.create(16)
    local ok_ground, found = call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b", fx_state.teleport.x, fx_state.teleport.y, fx_state.teleport.z + 1000.0, out_gz, out_gn)
    local ground_z = if ok_ground then buffer.readf32(out_gz, 0) else 0.0
    local ground_ok = ok_ground and found == true and ground_z == ground_z and ground_z > -500.0 and ground_z < 2000.0
    local tz: number? = nil
    if ground_ok then
        tz = ground_z + 1.15
    elseif fx_state.teleport.elapsed >= 6.0 then
        -- Le sol du repere n'a jamais charge : on retombe sur la hauteur z du repere lui-même.
        local wz = fx_state.teleport.z
        if type(wz) == "number" and wz == wz and wz > -500.0 and wz < 2000.0 then
            tz = wz + 1.0
            vise.log(string.format("thor: ground not readable at waypoint (ok=%s found=%s); using waypoint z %.1f", tostring(ok_ground), tostring(found), wz))
        end
    end
    if tz == nil then
        if fx_state.teleport.elapsed < 6.0 then
            return
        end
        fx_state.teleport.active = false
        fx_state.teleport.entity = nil
        if fx_state.teleport.scene_started then call("STREAMING::NEW_LOAD_SCENE_STOP", "->") end
        call("STREAMING::CLEAR_FOCUS", "->")
        fx_state.teleport.scene_started = false
        fx_state.teleport_cd = 1.0
        objective_line("Repere inaccessible : sol non charge.", 3.0)
        vise.log("thor: waypoint teleport cancelled; ground collision unavailable")
        return
    end
    local entity = fx_state.teleport.entity
    if entity == nil or not vise.native.handle_valid(entity) then
        fx_state.teleport.active = false
        fx_state.teleport.entity = nil
        if fx_state.teleport.scene_started then call("STREAMING::NEW_LOAD_SCENE_STOP", "->") end
        call("STREAMING::CLEAR_FOCUS", "->")
        fx_state.teleport.scene_started = false
        objective_line("Teleportation annulee : entite invalide.", 2.0)
        return
    end
    -- L'eclair saisit Thor : il devient la foudre et vole jusqu'au repere.
    local px, py, pz = pos_of(entity)
    local ox: number, oy: number, oz: number
    if px ~= nil and py ~= nil and pz ~= nil then
        ox, oy, oz = px, py, pz
    else
        ox, oy, oz = fx_state.teleport.x, fx_state.teleport.y, fx_state.teleport.z + 2.0
    end
    local dist = math.sqrt((fx_state.teleport.x - ox) ^ 2 + (fx_state.teleport.y - oy) ^ 2)
    fx_state.teleport.phase = "travel"
    fx_state.teleport.sx, fx_state.teleport.sy, fx_state.teleport.sz = ox, oy, oz
    fx_state.teleport.gx, fx_state.teleport.gy, fx_state.teleport.gz = fx_state.teleport.x, fx_state.teleport.y, tz
    fx_state.teleport.arc = math.clamp(dist * 0.28, 10.0, 60.0)
    fx_state.teleport.dur = math.clamp(0.6 + dist * 0.009, 0.8, 2.2)
    fx_state.teleport.tt = 0.0
    fx_state.teleport.trail = 0.0
    fx_state.teleport.lx, fx_state.teleport.ly, fx_state.teleport.lz = ox, oy, oz + 0.8
    fx_state.teleport.hidden = true
    call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", entity, 0.0, 0.0, 0.0)
    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", entity, false)
    strike(ox, oy, oz)
    add_arc({ { ox, oy, oz + 90 }, { ox, oy, oz + 0.6 } }, 0.3)
    light(ox, oy, oz + 1.0, 170, 225, 255, 14.0, 230.0)
    flash()
    shake(true, 1.0)
    fx_state.S.play("beam")
    objective_line("Vous devenez la foudre...", 2.0)
    vise.log(string.format("thor: lightning travel started: %.0f m, arc %.0f m, %.2f s", dist, fx_state.teleport.arc, fx_state.teleport.dur))
end

-- A bolt lands at (x, y, z) and jumps through whoever / whatever is near it.
-- power 0..1. Returns how many it jumped to.
local function chain_bolt(ped: string, x: number, y: number, z: number, power: number, from: { number }?): number
    local k = power_k()
    strike(x, y, z)
    -- the hit itself: a real blast at full charge, a shock under that
    explode(x, y, z, EXP_GRENADE, (0.8 + 1.9 * power) * (k / 1.5), power < 0.55, 0.1 + 0.4 * power)
    if power >= 0.55 then
        flash()
    end
    shake(power >= 0.7, 0.2 + 0.6 * power)
    local reach = 7.0 + 11.0 * power
    local max_n = 2 + math.floor(4.5 * power) + (if hammer_name ~= nil then 2 else 0)
    local picks = targets_near(ped, x, y, z, reach)
    local pts: { { number } } = {}
    if from ~= nil then
        table.insert(pts, from)
    end
    table.insert(pts, { x, y, z + 0.3 })
    local n = 0
    local blow_cars = power >= 0.95
    for _, t in picks do
        if n >= max_n then
            break
        end
        n += 1
        table.insert(pts, { t.x, t.y, t.z + 0.5 })
        local delay = 0.07 * n
        after(delay, function(_p: string)
            if not vise.native.handle_valid(t.h) then
                return
            end
            strike(t.x, t.y, t.z)
            explode(t.x, t.y, t.z, EXP_GRENADE, 0.5 + 0.7 * power, true, 0.05)
            if t.veh and blow_cars then
                if not car_blow_logged then
                    car_blow_logged = true
                    vise.log("thor: full-charge bolt blows the cars (VEHICLE::EXPLODE_VEHICLE)")
                end
                call("VEHICLE::EXPLODE_VEHICLE", "h,b,b,h->", t.h, true, false, _p)
            end
        end)
        after(delay + 0.06, function(_p: string)
            if not vise.native.handle_valid(t.h) then
                return
            end
            -- between the two callbacks the blast may have killed the target: never force a corpse
            if not t.veh then
                local ok_dead, dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", t.h, true)
                if ok_dead and dead == true then
                    return
                end
            end
            local dx, dy = t.x - x, t.y - y
            local d = math.max(0.3, math.sqrt(dx * dx + dy * dy))
            local f = (14.0 + 26.0 * power) * (k / 1.5)
            push(t.h, dx / d * f, dy / d * f, 9.0 + 10.0 * power)
        end)
    end
    add_arc(pts, 0.28 + 0.07 * n)
    if n > 0 then
        power_gain(0.008 + math.min(n, 6) * 0.002)
    end
    return n
end

-- ============================================================================
-- Lightning Vortex (Down arrow / D-pad Down): Thor calls the storm. Everything
-- within 30 m (enemies, cars) is dragged toward him by electric arcs for
-- ~1.3 s, then the storm lets go: a central blast, a shockwave that throws
-- them away, and a chain bolt on each one. Every push goes through
-- fx_state.push_alive so a corpse is never forced (that crashed the game).
-- ============================================================================
fx_state.vortex_start = function(ped: string)
    local v = fx_state.vortex
    if v.active then
        return
    end
    local px, py, pz = pos_of(ped)
    if px == nil or py == nil or pz == nil then
        return
    end
    v.active = true
    v.t = 0.0
    v.arc_t = 0.0
    fx_state.vortex_cd = 9.0
    flash()
    shake(true, 0.55)
    light(px, py, pz + 1.1, 150, 200, 255, 9.0, 130.0)
    local ring: { { number } } = {}
    for i = 0, 14 do
        local a = i / 14 * TWO_PI
        table.insert(ring, { px + math.cos(a) * 7.0, py + math.sin(a) * 7.0, pz + 0.25 })
    end
    add_arc(ring, 0.5)
    fx_state.S.play("whirl")
    objective_line("L'appel de la foudre !", 2.0)
    vise.log("thor: lightning vortex started")
end

fx_state.vortex_tick = function(ped: string, dt: number)
    local v = fx_state.vortex
    if not v.active then
        return
    end
    if fx_state.teleport.active then
        v.active = false
        return
    end
    v.t += dt
    local px, py, pz = pos_of(ped)
    if px == nil or py == nil or pz == nil then
        v.active = false
        return
    end
    local cx, cy, cz = px, py, pz + 1.1
    -- the vortex drags everything toward Thor (80 m reach)
    local list = targets_near(ped, cx, cy, cz, 80.0 * fx_state.pw_mult)
    for _, t in list do
        local dx, dy, dz = cx - t.x, cy - t.y, cz - t.z
        local d = math.sqrt(dx * dx + dy * dy + dz * dz)
        if d > 1.6 then
            local pull = (26.0 + d * 0.95) * fx_state.pw_mult
            fx_state.push_alive(t.h, t.veh, dx / d * pull, dy / d * pull, dz / d * pull * 0.35 + 7.0)
        end
    end
    -- arcs from Thor to every prey, plus a breathing light
    v.arc_t += dt
    if v.arc_t >= 0.055 then
        v.arc_t = 0.0
        light(cx, cy, cz, 150, 200, 255, 8.0, 100.0)
        local drawn = 0
        for _, t in list do
            if t.d > 2.2 and drawn < 14 then
                drawn += 1
                add_arc({ { cx, cy, cz }, { t.x, t.y, t.z + 0.6 } }, 0.09)
            end
        end
    end
    if v.t < v.dur then
        return
    end
    -- release: the storm lets go
    v.active = false
    flash()
    shake(true, 0.95)
    strike(cx, cy, cz)
    explode(cx, cy, cz, EXP_GRENADE, 2.6 * fx_state.pw_mult, true, 0.5)
    local n = shockwave(ped, cx, cy, cz, 45.0 * fx_state.pw_mult, 78.0 * fx_state.pw_mult, 32.0 * fx_state.pw_mult)
    local bolts = 0
    for _, t in targets_near(ped, cx, cy, cz, 45.0 * fx_state.pw_mult) do
        if bolts >= 10 then
            break
        end
        bolts += 1
        chain_bolt(ped, t.x, t.y, t.z, 0.5, { cx, cy, cz })
    end
    power_gain(0.16 + math.min(n, 8) * 0.018)
    fx_state.S.play("throw")
    if n > 0 then
        objective_line(string.format("La foudre a parle : %d cibles frappees !", n), 2.5)
    else
        objective_line("Le vortex n'a trouve aucune cible.", 1.5)
    end
    vise.log(string.format("thor: vortex released, %d thrown, %d bolted", n, bolts))
end

-- The arrival of a lightning teleport: Thor's judgement. A visible blast
-- wrecks the zone, nearby cars explode, the shockwave throws everything
-- away and bolts finish whoever is still standing. (Defined after
-- chain_bolt so it can use it; called from teleport_tick.)
fx_state.teleport_blast = function(ped: string, gx: number, gy: number, gz: number)
    explode(gx, gy, gz - 0.4, EXP_GRENADE, 7.5, false, 1.0)
    shake(true, 1.6)
    thor_flash_t = 0.3
    local victims = targets_near(ped, gx, gy, gz, 30.0)
    local blown = 0
    for _, v in victims do
        if v.veh and vise.native.handle_valid(v.h) then
            call("VEHICLE::EXPLODE_VEHICLE", "h,b,b,h->", v.h, true, false, ped)
            blown += 1
        end
    end
    for i = 1, 7 do
        local ang = i / 7 * TWO_PI + math.random() * 0.4
        local rr = 8.0 + math.random() * 6.0
        after(0.07 * i, function(_p: string)
            explode(gx + math.cos(ang) * rr, gy + math.sin(ang) * rr, gz + 0.3, EXP_GRENADE, 2.4 + math.random() * 1.4, false, 0.4)
        end)
    end
    local thrown = shockwave(ped, gx, gy, gz, 30.0, 85.0, 34.0)
    local bolt_n = 0
    for _, v in victims do
        if bolt_n >= 6 then
            break
        end
        if not v.veh then
            bolt_n += 1
            chain_bolt(ped, v.x, v.y, v.z, 0.5, { gx, gy, gz + 1.0 })
        end
    end
    vise.log(string.format("thor: teleport blast: %d cars blown, %d thrown, %d bolted", blown, thrown, bolt_n))
end

local function slam_at(ped: string, x: number, y: number, z: number, s: number, why: string)
    -- Impact standard : un éclair central, une explosion et une onde de choc.
    strike(x, y, z)
    explode(x, y, z - 0.5, EXP_GRENADE, 3.8 * s, s < 0.9, 0.8)
    flash()
    shake(true, math.min(2.2, 1.6 * s))
    thor_flash_t = math.clamp(0.35 * s, 0.12, 0.45)
    local n = shockwave(ped, x, y, z, 24 * s, 68 * s, 28 * s)
    vise.log(string.format("thor: THUNDER SLAM (%s, x%.2f) threw %d", why, s, n))
end

-- CHAOS D'ASGARD (RT + Fleche droite) : tous les PNJ proches (80 m) se
-- battent entre eux. ABI verifiee par la lib npc_director de VISE :
-- TASK_COMBAT_PED en (h,h,u32,i32,i32,i32->).
fx_state.chaos_start = function(ped: string)
    local px, py, pz = pos_of(ped)
    if px == nil then
        return
    end
    local list: { Target } = {}
    for _, t in targets_near(ped, px :: number, py :: number, pz :: number, 80.0 * fx_state.pw_mult) do
        if not t.veh and t.h ~= ped and vise.native.handle_valid(t.h) then
            local ok, dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", t.h, true)
            if not (ok and dead == true) then
                table.insert(list, t)
                if #list >= math.floor(28 * fx_state.pw_mult) then
                    break
                end
            end
        end
    end
    if #list < 2 then
        objective_line("Aucun mortel a fouetter dans la zone.", 1.5)
        vise.log("thor: chaos - no brawl targets")
        return
    end
    fx_state.chaos_cd = 20.0
    -- appariement circulaire : l'adversaire de chacun est le suivant de la liste
    for i = 1, #list do
        local foe = list[(i % #list) + 1]
        call("TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", list[i].h, foe.h, 0, 16, 0, 0)
    end
    flash()
    shake(true, 0.5)
    light(px :: number, py :: number, (pz :: number) + 1.0, 255, 190, 90, 12.0, 130.0)
    fx_state.S.play("whirl")
    objective_line(string.format("LE CHAOS D'ASGARD ! %d ames en rixe !", #list), 2.5)
    vise.log(string.format("thor: chaos of asgard - %d peds brawling", #list))
end

local function thunder_slam(ped: string, s: number, why: string)
    local px, py, pz = pos_of(ped)
    if px ~= nil then
        slam_at(ped, px :: number, py :: number, pz :: number, s, why)
    end
end

local function thunderclap(ped: string, x: number, y: number, z: number)
    local k = power_k()
    for i = 1, 5 do
        local a = (i / 5) * TWO_PI + math.random() * 0.5
        strike(x + math.cos(a) * 4.5, y + math.sin(a) * 4.5, z)
        add_arc({ { x, y, z + 1.0 }, { x + math.cos(a) * 4.5, y + math.sin(a) * 4.5, z + 0.3 } }, 0.4)
    end
    explode(x, y, z, EXP_GRENADE, 2.4 * (k / 1.5), true, 0.5)
    flash()
    shake(true, 1.1)
    thor_flash_t = 0.16
    local n = shockwave(ped, x, y, z, 12.0, 52.0 * (k / 1.5), 20.0)
    slowmo(0.4, 0.28)
    vise.log("thor: THUNDERCLAP threw " .. n)
end

-- STORM OF ASGARD: the sky empties around you, spiralling outward
local function ult_start(ped: string)
    local px, py, pz = pos_of(ped)
    if px == nil then
        return
    end
    ult_center = { px :: number, py :: number, pz :: number }
    ult_left = ULT_SECONDS
    ult_done = 0
    ult_cd = ULT_COOLDOWN
    title_text = "STORM OF ASGARD"
    title_left = 2.6
    objective_line("STORM OF ASGARD", 3)
    flash()
    shake(true, 1.4)
    thor_flash_t = 0.3
    fx_state.A.liftStart(ped)
    fx_state.V.say("storm", 45, 0.1)
    do
        local ok_a, up = call("ENTITY::IS_ENTITY_IN_AIR", "h->b", ped)
        if not flying and not (ok_a and up == true) and fx_state.A.have.asgard and fx_state.A.landing == nil then
            fx_state.A.land_start(ped, px :: number, py :: number, pz :: number, "asgard")
        end
    end
    vise.log("thor: STORM OF ASGARD")
end

local function ult_tick(ped: string, dt: number)
    if ult_left < 0 then
        return
    end
    if fx_state.A.liftTick(ped, dt) then
        return -- the sky waits until they are all up there
    end
    ult_left -= dt
    local done_frac = math.clamp(1.0 - ult_left / ULT_SECONDS, 0.0, 1.0)
    local want = math.floor(done_frac * ULT_STRIKES)
    local cx, cy, cz = ult_center[1], ult_center[2], ult_center[3]
    while ult_done < want do
        ult_done += 1
        local f = ult_done / ULT_STRIKES
        local a = ult_done * 2.39996 -- golden angle: even spiral
        local r = 5.0 + 42.0 * f
        local x, y = cx + math.cos(a) * r, cy + math.sin(a) * r
        strike(x, y, cz)
        explode(x, y, cz, EXP_GRENADE, 1.5, ult_done % 4 ~= 0, 0.12)
        add_arc({ { cx, cy, cz + 1.2 }, { (cx + x) / 2, (cy + y) / 2, cz + 3.0 + math.random() * 3.0 }, { x, y, cz + 0.3 } }, 0.3)
        if ult_done % 3 == 0 then
            flash()
            shake(true, 0.7)
        end
        if ult_done % 6 == 0 then
            shockwave(ped, x, y, cz, 9.0, 34.0, 14.0)
        end
    end
    if ult_left <= 0 then
        ult_left = -1
    end
end

-- ---------------------------------------------------------------- the real hammer, thrown
local function learn_hammer_model(ped: string, dt: number)
    if hammer_model ~= nil or hammer_name == nil then
        return
    end
    model_t -= dt
    if model_t > 0 then
        return
    end
    model_t = 0.5
    local ent = hammer_entity(ped)
    if ent == nil then
        return
    end
    local ok, m = call("ENTITY::GET_ENTITY_MODEL", "h->u64", ent)
    if ok and type(m) == "string" and #m > 0 then
        hammer_model = m
        vise.log("thor: Mjolnir's model is " .. m)
    end
end

local function real_finish(why: string, x: number?, y: number?, z: number?)
    local r = real
    real = nil
    real_active = false
    if r ~= nil then
        litter = r.ent
    end
    recall_from = if x ~= nil then { x :: number, y :: number, z :: number } else nil
    returning.active = recall_from ~= nil
    returning.elapsed, returning.duration = 0.0, 0.0
    real_active = returning.active
    gone_t = 0.7
    vise.log("thor: thrown hammer: " .. why)
end

-- Follow a rising curve into the live hand. The existing inventory swap finishes the catch.
local function return_tick(ped: string, dt: number)
    local start = recall_from
    if not returning.active or start == nil then return end
    if hammer_name ~= nil then
        returning.active, real_active = false, false
        litter, recall_from = nil, nil
        return
    end
    returning.elapsed += dt
    local px, py, pz = pos_of(ped)
    if px ~= nil then
        local x,y,z = hand(ped, HAND_R, px, py :: number, pz :: number)
        local dx,dy,dz = x-start[1], y-start[2], z-start[3]
        if returning.duration == 0 then
            returning.duration = math.clamp(math.sqrt(dx*dx+dy*dy+dz*dz)/95, 0.24, 0.85)
            returning.last = start
        end
        local u = math.clamp((returning.elapsed-0.09)/returning.duration, 0, 1)
        if u == 0 then return end
        fx_state.S.recall()
        local t = u*(0.42+0.58*u)
        local lift = math.min(4, returning.duration*7)*4*t*(1-t)
        local point = {start[1]+dx*t, start[2]+dy*t, start[3]+dz*t+lift}
        local obj = litter
        if obj and vise.native.handle_valid(obj) then
            local ok, model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", obj)
            if ok and hammer_model ~= nil and model == hammer_model then
                call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", obj, 0,0,0)
                call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", obj, point[1],point[2],point[3], false,false,false,0.0)
            elseif ok and hammer_model ~= nil then
                litter = nil
            end
        elseif obj ~= nil then
            -- The object the game threw can vanish on a hard hit: forget it now, so the recall
            -- never hands a dead handle to the game's delete routine (that faulted the game).
            litter = nil
        end
        add_arc({returning.last,point}, 0.11)
        light(point[1],point[2],point[3],145,205,255,4,65)
        if u < 1 then
            returning.last = point
            return
        end
        recall_from = returning.last
    elseif returning.elapsed < 1 then
        return
    end
    returning.active, real_active = false, false
    gone_t, hammer_t = 1.0, 0.0
end

-- Choisit une prochaine cible vivante, non-joueur et jamais frappée par ce lancer.
local function real_next_target(ped: string, x: number, y: number, z: number, seen: { [string]: boolean }): string?
    for _, target in targets_near(ped, x, y, z, 36.0) do
        if not target.veh and not seen[target.h] then
            local ok_dead, dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", target.h, true)
            local ok_player, is_player = call("PED::IS_PED_A_PLAYER", "h->b", target.h)
            if not (ok_dead and dead == true) and not (ok_player and is_player == true) then
                return target.h
            end
        end
    end
    return nil
end

-- Follows the hammer the game threw. It chains through nearby enemies before returning.
local function real_tick(ped: string, dt: number)
    local r = real
    if r == nil then
        return
    end
    r.t += dt
    local px, py, pz = pos_of(ped)
    if px == nil or r.t > 24.0 then
        real_finish("lost track of it", nil, nil, nil)
        return
    end
    if r.ent == nil or not vise.native.handle_valid(r.ent :: string) then
        -- the object in your hand is gone: the flying one is a new object of the same model
        r.ent = nil
        r.has = false
        if hammer_model ~= nil and r.find_t < 0.7 then
            r.find_t += dt
            for _, mission in { true, false } do
                local ok, h = call("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", px :: number, py :: number, pz :: number, 80.0, hammer_model :: string, 0, mission)
                if ok and type(h) == "string" and vise.native.handle_valid(h) then
                    r.ent = h
                    break
                end
            end
        else
            real_finish("no hammer object found in the world", nil, nil, nil)
        end
        return
    end
    local x, y, z = pos_of(r.ent :: string)
    if x == nil then
        r.ent = nil
        return
    end
    local X, Y, Z = x :: number, y :: number, z :: number
    if not r.has then
        r.has, r.lx, r.ly, r.lz = true, X, Y, Z
        return
    end
    local speed = math.sqrt((X - r.lx) ^ 2 + (Y - r.ly) ^ 2 + (Z - r.lz) ^ 2) / dt
    local away = math.sqrt((X - (px :: number)) ^ 2 + (Y - (py :: number)) ^ 2 + (Z - (pz :: number)) ^ 2)
    if r.target ~= nil then
        r.homing_age += dt
        if vise.native.handle_valid(r.target) then
            local tx, ty, tz = pos_of(r.target)
            if tx ~= nil then
                local dx, dy, dz = (tx :: number) - X, (ty :: number) - Y, (tz :: number) + 0.35 - Z
                local distance = math.max(0.1, math.sqrt(dx * dx + dy * dy + dz * dz))
                if distance > 1.6 then
                    local homing_speed = math.max(THROW_SPEED_FULL, 76.0 + 8.0 * r.power)
                    call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", r.ent :: string, dx / distance * homing_speed, dy / distance * homing_speed, dz / distance * homing_speed)
                else
                    -- Le contact est validé même si le modèle du marteau manque légèrement sa collision.
                    X, Y, Z = tx :: number, ty :: number, (tz :: number) + 0.35
                    speed = 0.0
                    r.target_contact = true
                    call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", r.ent :: string, 0.0, 0.0, 0.0)
                    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", r.ent :: string, X, Y, Z, false, false, false, 0.0)
                end
            else
                r.target = nil
                r.target_contact = true -- cible disparue : reprendre la recherche depuis la position actuelle
                r.homing_age = 0.0
            end
        else
            r.target = nil
            r.target_contact = true -- handle invalide : reprendre la recherche depuis la position actuelle
            r.homing_age = 0.0
        end
    end
    if not r.flew then
        if speed > 6.0 and away > 1.5 then
            r.flew = true
            r.peak = speed
            if speed < 100 then
                -- held throw: the same direction the game threw it, faster (so it also carries further)
                local m = math.min(100 / speed, 1.5 + THROW_BOOST * r.power)
                local vx, vy, vz = (X - r.lx) / dt * m, (Y - r.ly) / dt * m, (Z - r.lz) / dt * m + 1.5 * r.power
                call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", r.ent :: string, vx, vy, vz)
                r.peak = speed * m
                vise.log(string.format("thor: throw, power %.2f: %.0f -> %.0f m/s", r.power, speed, speed * m))
            end
        elseif r.t > 0.9 then
            real_finish("dropped, not thrown", nil, nil, nil)
            return
        end
    else
        r.peak = math.max(r.peak, speed)
        add_arc({ { r.lx, r.ly, r.lz }, { X, Y, Z } }, 0.14)
        light(X, Y, Z, 130, 185, 255, 5.0, 70.0)
        -- it hit something: it lost half its speed in one step, or it has all but stopped
        local slowed = speed < r.prev * 0.5 or speed < 3.0
        local reached_target = r.target_contact or (r.target ~= nil and r.homing_age >= 0.18 and slowed)
        if reached_target or (r.target == nil and r.prev > 0 and slowed) then
            local k = power_k()
            -- Un impact alimente la foudre, repousse les cibles et charge la jauge.
            local power = math.clamp(0.3 + 0.7 * r.power, 0.3, 1.0)
            local n = chain_bolt(ped, X, Y, Z, power, nil)
            local thrown = shockwave(ped, X, Y, Z, 5.0 + 6.0 * r.power, (28.0 + 30.0 * r.power) * (k / 1.5), 10.0 + 10.0 * r.power)
            r.hits += 1
            if r.target ~= nil then r.seen[r.target] = true end
            for _, nearby_target in targets_near(ped, X, Y, Z, 2.6) do
                if not nearby_target.veh then r.seen[nearby_target.h] = true end
            end
            local next_target = real_next_target(ped, X, Y, Z, r.seen)
            thor_flash_t = 0.08 + 0.1 * r.power
            if r.power >= 0.8 then
                slowmo(0.45, 0.2)
            end
            if next_target ~= nil then
                r.target = next_target
                r.homing_age = 0.0
                r.target_contact = false
                r.prev = math.max(THROW_SPEED_FULL, 76.0 + 8.0 * r.power)
                r.lx, r.ly, r.lz = X, Y, Z
                vise.log(string.format("thor: Mjolnir chains to enemy %d (impact %d, nearby targets pushed %d, lightning jumps %d)", r.hits + 1, r.hits, thrown, n))
                return
            end
            real_finish(string.format("returned after %d impacts (%.0f m, power %.2f): threw %d, chained %d", r.hits, away, r.power, thrown, n), X, Y, Z)
            return
        end
    end
    r.prev = speed
    r.lx, r.ly, r.lz = X, Y, Z
end

-- Additive rotations around the character's right axis. Measure the local
-- axis of each joint once while upright, before applying any lean.
local motion: any = {
    yaw=0, pitch=0, roll=0, recovery=0, diveTime=0, hover=0,
    joints={}, owner=nil, id=nil, reported=false, clip=false,
}
local function clear_motion()
    if motion.id then
        pcall(motion.api.clear,motion.id)
        motion.id = nil
    end
    motion.owner = nil
    motion.recovery = 0
    table.clear(motion.joints)
end

local function joint_axis(ped: string, tag: number, yaw: number)
    local function sample(a,b,c)
        local ok,x,y,z = call("PED::GET_PED_BONE_COORDS","h,i32,v3->v3",ped,tag,a,b,c)
        if ok and type(x)=="number" and type(y)=="number" and type(z)=="number" then
            return x*math.cos(yaw)+y*math.sin(yaw)
        end
        return nil
    end
    local origin=sample(0,0,0)
    local x,y,z=sample(0.25,0,0),sample(0,0.25,0),sample(0,0,0.25)
    if not origin or not x or not y or not z then return nil end
    x,y,z=x-origin,y-origin,z-origin
    local n=math.sqrt(x*x+y*y+z*z)
    if n>0.20 and n<0.30 then return {x/n,y/n,z/n} end
    return nil
end

local function bind_motion(ped: string)
    clear_motion()
    local api=vise.anim and vise.anim.pose
    if not api or type(api.set)~="function" or type(api.clear)~="function" or #ped<8 then return end
    local ok,_,_,yaw=call("ENTITY::GET_ENTITY_ROTATION","h,i32->v3",ped,ROT_ORDER_ZYX)
    if not ok or type(yaw)~="number" then return end
    local b=buffer.fromstring(ped)
    local lo=string.format("%08x%08x",buffer.readu32(b,4),buffer.readu32(b,0))
    local hi=if #ped>=16 then string.format("%08x%08x",buffer.readu32(b,12),buffer.readu32(b,8)) else "0000000000000000"
    -- The pose service answered "not_found" for the low-64-bit id. It is not written down which
    -- form of the ped it wants, so each one is tried on the first joint and the one it takes is kept.
    local ids: { any } = { "0x"..lo, ped, "0x"..hi..lo, "0x"..hi, buffer.readu32(b,0), lo }
    local names = { "low 64 hex", "the 16-byte handle", "all 128 bits hex", "high 64 hex", "low 32 number", "low 64 hex without 0x" }
    local identity={rot={x=0,y=0,z=0,w=1},weight=1,additive=true}
    local id: any = nil
    local first = "skel_r_upperarm"
    local order = if fx_state.id_way ~= nil then { fx_state.id_way } else { 1, 2, 3, 4, 5, 6 }
    for _, i in order do
        local good,accepted,why=pcall(api.set,ids[i],first,identity)
        if fx_state.bind_logs < 14 then
            fx_state.bind_logs += 1
            vise.log(string.format("thor: pose service, ped as %s -> %s %s %s", names[i], tostring(good), tostring(accepted), tostring(why)))
        end
        if good and accepted==true then
            id = ids[i]
            if fx_state.id_way == nil then
                fx_state.id_way = i
                vise.log("thor: pose service takes the ped as "..names[i].." (handle "..hi.." "..lo..")")
            end
            break
        end
    end
    if id == nil then
        if fx_state.bind_logs < 15 then
            fx_state.bind_logs += 1
            vise.log("thor: pose service took the ped in none of its forms (handle "..hi.." "..lo.."); body pose stays off, the clip is used")
        end
        return
    end
    pcall(api.clear,id)
    for _,bone in {
        {"SKEL_R_UpperArm",40269}, {"SKEL_L_UpperArm",45509},
        {"SKEL_R_Thigh",51826}, {"SKEL_L_Thigh",58271},
        {"SKEL_R_Calf",36864}, {"SKEL_L_Calf",63931},
        {"SKEL_Head",31086}, {"SKEL_Spine2",24818},
    } do
        local a=joint_axis(ped,bone[2],yaw)
        local good,accepted,why=false,nil,nil
        if a then
            -- the pose API takes the lowercase bone name
            good,accepted,why=pcall(api.set,id,string.lower(bone[1]),identity)
            if good and accepted==true then
                motion.api,motion.id,motion.owner=api,id,ped
                table.insert(motion.joints,{name=bone[1],axis=a,angle=0})
            end
        end
        if not motion.reported then
            vise.log(string.format("thor: joint %s: axis %s, pose.set -> %s %s %s", bone[1],
                if a then string.format("%.2f %.2f %.2f",a[1],a[2],a[3]) else "NOT MEASURED (bone tag "..bone[2].." gave no usable offsets)",
                tostring(good),tostring(accepted),tostring(why)))
        end
    end
    vise.log("thor: motion joints accepted "..#motion.joints.."/8")
    motion.reported=true
    if #motion.joints<2 or motion.joints[1].name~="SKEL_R_UpperArm" then clear_motion() end
end

local function animate_motion(dt: number, reach: number, tuck: number, look: number, impact: number)
    if not motion.id then return end
    local sway=math.sin(clock*3.6)*0.055*tuck
    local angles={
        SKEL_R_UpperArm=0.24+2.26*reach-0.4*impact,
        SKEL_L_UpperArm=-0.17-0.48*reach+0.43*impact+sway,
        SKEL_R_Thigh=0.10+0.54*tuck+0.35*impact+sway,
        SKEL_L_Thigh=-0.10+0.17*tuck+0.42*impact,
        SKEL_R_Calf=-0.20-0.66*tuck-0.5*impact,
        SKEL_L_Calf=-0.08-0.39*tuck-0.74*impact-sway,
        SKEL_Head=0.54*look-0.20*reach*tuck,
        SKEL_Spine2=0.13*look-0.42*impact,
    }
    local alpha=1-math.exp(-dt*(if impact>0 then 22 else 12))
    for _,j in motion.joints do
        j.angle += (angles[j.name]-j.angle)*alpha
        local h=j.angle*0.5
        local v,k=j.axis,math.sin(h)
        local ok,accepted=pcall(motion.api.set,motion.id,string.lower(j.name),{
            rot={x=v[1]*k,y=v[2]*k,z=v[3]*k,w=math.cos(h)},additive=true,weight=1,
        })
        if not ok or accepted~=true then clear_motion() return end
    end
end

-- ---------------------------------------------------------------- lock-on
-- Whoever is closest to the middle of where you look and can actually be seen from there. The one
-- you already have is kept until you clearly look away, so it never jumps between two people.
fx_state.T = { h = nil, veh = false, t = 0.0, x = 0.0, y = 0.0, z = 0.0, d = 0.0, show = false, a = 0.0, hud = nil }
fx_state.T.dead = function(t: any): boolean
    if t.veh then
        local ok, gone = call("ENTITY::IS_ENTITY_DEAD", "h,b->b", t.h, false)
        return ok and gone == true
    end
    local ok, gone = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", t.h, true)
    if ok and gone == true then
        return true
    end
    local ok_p, me = call("PED::IS_PED_A_PLAYER", "h->b", t.h)
    return ok_p and me == true
end
fx_state.T.clear = function()
    local T = fx_state.T
    T.h, T.hud = nil, nil
end
fx_state.T.tick = function(ped: string, dt: number, show: boolean, wide: number)
    local T = fx_state.T
    T.show = show
    if not fx_state.C.lock then
        T.clear()
        return
    end
    T.t -= dt
    if T.t <= 0 then
        T.t = 0.1
        local ok, cx, cy, cz = call("CAMERA::GET_GAMEPLAY_CAM_COORD", "->v3")
        local px, py, pz = pos_of(ped)
        if not ok or type(cx) ~= "number" or px == nil then
            T.clear()
            return
        end
        local fx, fy, fz = cam_forward()
        local list = {}
        for _, t in targets_near(ped, px, py :: number, pz :: number, 170) do
            local dx, dy, dz = t.x - cx, t.y - cy, t.z + 0.2 - cz
            local d = math.max(0.1, math.sqrt(dx * dx + dy * dy + dz * dz))
            local off = math.acos(math.clamp((dx * fx + dy * fy + dz * fz) / d, -1, 1))
            local mine = t.h == T.h
            -- a person is about a metre wide: up close they fill more of the view
            local cone = wide * (if mine then 1.6 else 1.0) + math.atan2(if t.veh then 1.6 else 0.6, d)
            if off < cone and t.d > 1.2 then
                table.insert(list, { t = t, d = d, s = off * (if mine then 0.5 else 1.0) + d * 0.0005 + (if t.veh then 0.05 else 0.0) })
            end
        end
        table.sort(list, function(a, b) return a.s < b.s end)
        local found = nil
        for i = 1, math.min(#list, 4) do
            local t = list[i].t
            if not T.dead(t) then
                local k = math.min(3.0, list[i].d * 0.5) / list[i].d -- the look starts past your own shoulder
                local sx, sy, sz = cx + (t.x - cx) * k, cy + (t.y - cy) * k, cz + (t.z + 0.3 - cz) * k
                local hx, hy, hz, hit = probe(ped, sx, sy, sz, t.x, t.y, t.z + 0.3)
                local far = math.sqrt((hx - t.x) ^ 2 + (hy - t.y) ^ 2 + (hz - t.z) ^ 2)
                if not hit or far < (if t.veh then 4.0 else 1.5) then
                    found = t
                    break
                end
            end
        end
        if found == nil then
            T.h = nil
        elseif found.h ~= T.h then
            T.h, T.veh, T.a = found.h, found.veh, 0.0
        end
    end
    if T.h == nil or not vise.native.handle_valid(T.h) then
        T.clear()
        return
    end
    local x, y, z = pos_of(T.h)
    if x == nil then
        T.clear()
        return
    end
    T.x, T.y, T.z = x, y :: number, (z :: number) + (if T.veh then 0.1 else 0.25)
    local px, py, pz = pos_of(ped)
    if px ~= nil then
        T.d = math.sqrt((T.x - px) ^ 2 + (T.y - (py :: number)) ^ 2 + (T.z - (pz :: number)) ^ 2)
    end
    T.a = math.min(1.0, T.a + dt * 7)
    local sx, sy = to_screen(T.x, T.y, T.z)
    T.hud = if show and sx ~= nil then { sx, sy, T.d } else nil
end

-- ---------------------------------------------------------------- Astra's custom clips
-- Six clips animated on the game's own skeleton (mods/stream/addon/thor@*.zcd, streamed by
-- vise-vfs): fly, hover, raise, land, swing, throw. A clip whose file is missing, or that never
-- starts on the body, is switched off and the old behaviour for that move stays.
fx_state.A = {
    dict = { fly = "thor@fly3", hover = "thor@hover3", launch = "thor@launch", stop = "thor@stop", whirl = "thor@whirl", raise = "thor@raise", land = "thor@land", swing = "thor@swing", throw = "thor@throw",
        strike1 = "thor@strike1", strike2 = "thor@strike2", strike3 = "thor@strike3", throw3 = "thor@throw3", catch = "thor@catch", beam = "thor@beam", beamair = "thor@beamair", asgard = "thor@asgard",
        salute = "thor@salute", salutehold = "thor@salutehold", arrival = "thor@arrival", summon = "thor@summon", skystrike = "thor@skystrike" },
    clip = { fly = "fly3_loop", hover = "hover3_loop", launch = "launch", stop = "stop", whirl = "whirl_loop", raise = "raise_loop", land = "land", swing = "swing", throw = "throw",
        strike1 = "strike1", strike2 = "strike2", strike3 = "strike3", throw3 = "throw3", catch = "catch", beam = "beam_loop", beamair = "beamair_loop", asgard = "asgard",
        salute = "salute", salutehold = "salute_loop", arrival = "arrival", summon = "summon_loop", skystrike = "skystrike" },
    -- the hammer raise: "salute" lifts it (once, full extension at 0.67 s, done at 1.0 s), then
    -- "salutehold" holds it overhead. salute_at = when the lift began, struck = the sky answered.
    salute_at = -100.0, struck = false,
    -- seconds into each strike when the hammer lands
    contact = { 0.27, 0.29, 0.47 }, step = 0, step_at = -10.0, strike = nil,
    -- the summoning: kneeling "summon" loop while you call the storm, then "skystrike" once from
    -- the launch (apex, strike down, impact 1.2 s in, release at 1.97 s)
    summon_on = false, sky = false, kneel = false,
    -- the feet-first landing "arrival" is animated in place too; it is started at its contact
    -- frame (8 of 56). How far to lower you from then on, every 0.1 s (metres)
    arrival_drop = { 0.0, 0.222, 0.173, 0.134, 0.104, 0.082, 0.07, 0.065, 0.054, 0.036, 0.019, 0.006, 0.0, 0.0, 0.0, 0.0, 0.0 },
    have = {}, scan_t = 0.0, scanned = false, tries = 0, logs = 0,
    cur = nil, cur_at = 0.0, cur_ok = false, fly_clip = "hover",
    -- how a whole-body clip is put on the player; the first one seen playing is kept for good
    modes = { "whole body, beside the game's own task", "whole body, as the main task", "upper body, beside the game's own task" },
    mode = nil, probe = 1, round = 0,
    attacks = true, -- swing / throw are laid over the game's own attack (upper body); false = off
    landing = nil,
    -- the landing clip is animated in place (hips fixed, feet lifting): how far to lower you so
    -- the knee and fist touch the ground, every 0.1 s of the clip (metres)
    land_drop = { 0.155, 0.147, 0.138, 0.318, 0.425, 0.425, 0.425, 0.413, 0.378, 0.286, 0.188, 0.096, 0.017, 0.0, 0.0, 0.0 },
}
do
    local m = vise.storage.get("thor_anim_mode")
    if type(m) == "number" and m >= 1 and m <= #fx_state.A.modes then
        fx_state.A.mode = math.floor(m)
    end
    fx_state.A.grip_at = -100.0
end

-- these play once; everything else handed to A.base is a loop
fx_state.A.single = { salute = true, launch = true, stop = true }
-- The clips carry half a turn, so an instant with no clip on the body flips him backwards. A clip
-- is therefore let go a moment AFTER the next one has started, never before.
fx_state.A.fadeNow = function(ped: string?, blend: number)
    local A = fx_state.A
    local f = A.fade
    A.fade = nil
    if f ~= nil and ped ~= nil and f.name ~= A.cur then
        pcall(vise.anim.stop, ped, A.dict[f.name], A.clip[f.name], blend)
    end
end
fx_state.A.fadeTick = function(ped: string)
    local A = fx_state.A
    if A.fade ~= nil and clock >= A.fade.at then
        A.fadeNow(ped, 0.12)
    end
end
fx_state.A.letGo = function(ped: string?, wait: number)
    local A = fx_state.A
    if A.cur ~= nil then
        local name = A.cur
        A.cur = nil
        A.fadeNow(ped, 0.0)
        A.fade = { name = name, at = clock + wait }
    end
end
fx_state.A.say = function(line: string)
    local A = fx_state.A
    if A.logs < 60 then
        A.logs += 1
        vise.log("thor: " .. line)
    end
end

-- which of the six clips vise-vfs has registered (asked once a second until all are in)
fx_state.A.scan = function(dt: number)
    local A = fx_state.A
    if A.scanned then
        return
    end
    A.scan_t -= dt
    if A.scan_t > 0 then
        return
    end
    A.scan_t = 1.0
    A.tries += 1
    local api: any = vise.anim
    if not api or type(api.list_custom) ~= "function" or type(api.play) ~= "function" or type(api.is_playing) ~= "function" then
        A.scanned = true
        vise.log("thor: this VISE has no custom animation player, the old poses stay")
        return
    end
    local ok, list = pcall(api.list_custom)
    if ok and type(list) == "table" then
        for _, a in list do
            if type(a) == "table" and type(a.name) == "string" then
                local nm = string.gsub(string.lower(a.name), "%.zcd$", "")
                for k, d in A.dict do
                    if nm == d then
                        if not A.have[k] and type(api.request_dict) == "function" then
                            pcall(api.request_dict, d) -- loaded ahead, so the first play starts at once
                        end
                        A.have[k] = true
                    end
                end
            end
        end
    end
    local n, total, missing = 0, 0, {}
    for k in A.dict do
        total += 1
        if A.have[k] then
            n += 1
        else
            table.insert(missing, k)
        end
    end
    if n == total or A.tries >= 30 then
        A.scanned = true
        vise.log(string.format("thor: custom clips registered %d/%d%s", n, total, if n < total then " (missing: " .. table.concat(missing, ", ") .. "; those moves keep the old pose)" else ""))
    end
end

fx_state.A.opts = function(loop: boolean): any
    local A = fx_state.A
    local m = A.mode or A.probe
    local o: any = { loop = loop, rate = 1, blend_in = 0.22, blend_out = 0.2, auto_request = true, timeout = 1 }
    if not loop then
        o.hold_last_frame = true -- a lift that ends in a held pose (the next clip takes over from it)
    end
    if m == 1 then
        o.secondary = true
    elseif m == 3 then
        o.secondary = true
        o.upper_body = true
    end
    return o
end

-- the looping clip the body is in (fly / hover / raise), or nil for none. true = a custom clip
-- has the body, false = it doesn't (the caller falls back to the old pose).
fx_state.A.base = function(ped: string?, name: string?): boolean
    local A = fx_state.A
    if name ~= nil and not A.have[name] then
        name = nil
    end
    if name == A.cur then
        if name == nil then
            return false
        end
        if not A.cur_ok and ped ~= nil then
            local since = clock - A.cur_at
            if since > 0.5 then
                local okp, p = pcall(vise.anim.is_playing, ped, A.dict[name], A.clip[name])
                if okp and p == true then
                    A.cur_ok = true
                    if A.mode == nil then
                        A.mode = A.probe
                        vise.storage.set("thor_anim_mode", A.mode)
                        vise.log("thor: custom clips PLAY on you as: " .. A.modes[A.mode] .. " (kept)")
                    end
                    A.say("clip " .. name .. " is on the body")
                    A.live, A.live_at = true, clock
                elseif since > 1.5 then
                    A.say(string.format("clip %s did not start as: %s (%s)", name, A.modes[A.mode or A.probe], tostring(p)))
                    pcall(vise.anim.stop, ped, A.dict[name], A.clip[name], 0.0)
                    A.cur = nil
                    A.round += 1
                    if A.mode == nil then
                        A.probe = A.probe % #A.modes + 1
                    end
                    if A.round >= #A.modes * 2 then
                        A.round = 0
                        A.have[name] = false
                        vise.log("thor: clip " .. name .. " never started in any way, switched off (old pose for that move)")
                    end
                    return false
                end
            end
        end
        -- Something in the game can knock a clip off the body (seen 12/20/2026: the kneel
        -- started, then stopped half a second later). Checked four times a second: if it has
        -- stopped while it is still wanted, it is put straight back on.
        if A.cur_ok and ped ~= nil and not A.single[name] and clock - (A.live_at or 0.0) > 0.25 then
            A.live_at = clock
            local okp, p = pcall(vise.anim.is_playing, ped, A.dict[name], A.clip[name])
            if name == "summon" then
                if not okp then return true end
                A.misses = if p == true then 0 else A.misses + 1
                if A.misses < 2 then return true end
                A.misses = 0
                local resume = A.opts(true)
                resume.start_phase = ((clock - A.cur_at) * 30 / 51) % 1
                resume.blend_in = 0.1
                pcall(vise.anim.play, ped, A.dict[name], A.clip[name], resume)
                A.say("summon interrupted, resumed at current phase")
                return true
            end
            A.live = okp and p == true
            if not A.live then
                A.dropped = (A.dropped or 0) + 1
                local o = A.opts(true)
                o.blend_in = 0.1
                pcall(vise.anim.play, ped, A.dict[name], A.clip[name], o)
                A.say(string.format("clip %s had stopped, put back on (%d)", name, A.dropped))
            end
        end
        return true
    end
    A.letGo(ped, if name == nil then 0.1 else 0.28)
    if name == nil or ped == nil then
        return false
    end
    if A.fade ~= nil and A.fade.name == name then
        A.fadeNow(ped, 0.0) -- the same clip again: from its start
    end
    local okp, r = pcall(vise.anim.play, ped, A.dict[name], A.clip[name], (function()
        local o = A.opts(not A.single[name])
        if name == "launch" then
            o.blend_in = 0.12
        end
        return o
    end)())
    local status = if okp and type(r) == "table" then tostring(r.status) else tostring(r)
    A.say(string.format("clip %s asked for (%s) -> %s", name, A.modes[A.mode or A.probe], status))
    if not okp or status == "unavailable" then
        A.have[name] = false
        vise.log("thor: clip " .. name .. " is unavailable, switched off (old pose for that move)")
        return false
    end
    A.live, A.misses = nil, 0
    A.cur, A.cur_at, A.cur_ok = name, clock, false
    return true
end

-- a clip played once. upper = laid over the game's own action on the upper body (swing, throw);
-- otherwise the whole body, holding its last frame (landing).
fx_state.A.once = function(ped: string, name: string, upper: boolean, phase: number?): boolean
    local A = fx_state.A
    if not A.have[name] then
        return false
    end
    local o: any = { loop = false, rate = 1, blend_in = 0.08, blend_out = 0.18, auto_request = true, timeout = 1 }
    if phase ~= nil then
        o.start_phase = phase -- start part-way in (0..1 of the clip)
    end
    if upper then
        o.upper_body = true
        o.secondary = true
    else
        -- landings hold their last frame until the script lets go; the throw just ends
        o.hold_last_frame = name == "land" or name == "arrival" or name == "skystrike" or name == "asgard"
        if (A.mode or A.probe) ~= 2 then
            o.secondary = true
        end
    end
    if name == "throw3" or string.sub(name, 1, 6) == "strike" or name == "catch" then
        o.blend_in, o.blend_out = 0.06, 0.24
    end
    if name == "throw" then
        o.rate = 1.0
        o.blend_in = 0.06
        o.hold_last_frame = false
    end
    local okp, r = pcall(vise.anim.play, ped, A.dict[name], A.clip[name], o)
    local status = if okp and type(r) == "table" then tostring(r.status) else tostring(r)
    A.say(string.format("clip %s played once -> %s", name, status))
    if not okp or status == "unavailable" then
        A.have[name] = false
        return false
    end
    return true
end

-- the landing: you are held where you came down while the clip kneels and rises, and lowered by
-- what the clip lifts the feet, so the knee and fist are on the ground.
-- kind: "land" (superhero landing, after a hard slam), "arrival" (feet first, a normal flight
-- landing, started at its contact frame) or "skystrike" (the summoning's strike, which has been
-- playing since the launch: only the hold and the lowering are taken over here).
fx_state.A.land_start = function(ped: string, x: number, y: number, z: number, kind: string?)
    local A = fx_state.A
    local name = kind or "land"
    if not A.have[name] then
        return
    end
    A.letGo(ped, 0.15)
    call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
    if name == "skystrike" then
        A.landing = { name = name, t = 0.0, seen_at = 0.0, lead = 1.2, dur = 0.77, x = x, y = y, z = z }
        return
    end
    if not A.once(ped, name, false, if name == "arrival" then 7 / 55 else nil) then
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, false)
        return
    end
    A.landing = { name = name, t = 0.0, seen_at = -1.0, lead = 0.0, dur = if name == "asgard" then 2.6 elseif name == "arrival" then 1.55 else 1.45, x = x, y = y, z = z }
end

-- the skystrike clip, seconds into it -> how far to lower you (metres): kneeling at the start,
-- nothing in the air, down on fist and knee from the impact (1.2 s), up again by 1.87 s
fx_state.A.sky_drop = function(ct: number): number
    local f = ct * 30 + 1
    if f < 5 then
        return 0.43
    elseif f < 10 then
        return 0.43 * (10 - f) / 5
    elseif f < 33 then
        return 0.0
    elseif f < 37 then
        return 0.43 * (f - 33) / 4
    elseif f < 44 then
        return 0.43
    end
    return 0.43 * math.clamp((57 - f) / 13, 0, 1)
end

fx_state.A.land_stop = function(ped: string?)
    local A = fx_state.A
    local L = A.landing
    if L == nil then
        return
    end
    A.landing = nil
    if L.name == "skystrike" then
        A.sky = false
    end
    if ped ~= nil then
        pcall(vise.anim.stop, ped, A.dict[L.name], A.clip[L.name], 0.25)
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, L.x, L.y, L.z, false, false, false, 0.0)
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, false)
    end
end

-- true while the landing has you
fx_state.A.land_tick = function(ped: string, dt: number): boolean
    local A = fx_state.A
    local L = A.landing
    if L == nil then
        return false
    end
    L.t += dt
    if L.seen_at < 0 then
        local okp, p = pcall(vise.anim.is_playing, ped, A.dict[L.name], A.clip[L.name])
        if okp and p == true then
            L.seen_at = L.t
            A.say("landing clip " .. L.name .. " is on the body")
        elseif L.t > 1.0 then
            A.round += 1
            A.say("landing clip " .. L.name .. " did not start (" .. tostring(p) .. "), let go")
            if A.round >= 3 then
                A.have[L.name] = false
                vise.log("thor: landing clip " .. L.name .. " never started, switched off")
            end
            A.land_stop(ped)
            return false
        end
    end
    local d = 0.0
    if L.seen_at >= 0 then
        local ct = L.t - L.seen_at
        if ct >= L.dur then
            A.land_stop(ped)
            return false
        end
        if L.name == "skystrike" then
            d = A.sky_drop(L.lead + ct)
        elseif L.name ~= "asgard" then
            local tab = if L.name == "arrival" then A.arrival_drop else A.land_drop
            local f = ct * 10 + 1
            local i = math.floor(f)
            local n = #tab
            local a, b = tab[math.min(i, n)], tab[math.min(i + 1, n)]
            d = a + (b - a) * (f - i)
        end
    end
    if L.name ~= "asgard" then -- that clip is on the ground by itself
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, L.x, L.y, L.z - d, true, true, true, 0.0)
    end
    call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", ped, 0.0, 0.0, 0.0)
    return true
end

local function pose_on(ped: string, dt: number)
    if not pose_frozen then
        bind_motion(ped)
        local ok_m, male = call("PED::IS_PED_MALE", "h->b", ped)
        pose_anim = if ok_m and male == false then THOR_ARMS_F else THOR_ARMS_M
        call("STREAMING::REQUEST_ANIM_DICT", "u32->", (pose_anim :: { number })[1])
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
        pose_frozen = true
        pose_ok = false
        pose_check = 0.0
    end
    -- Astra's clip for this moment: flying / hovering in the air; on the ground the hammer is
    -- lifted ("salute", once) and then held overhead ("salutehold"). Without those two, the
    -- older raise loop.
    do
        local A = fx_state.A
        local nm = "raise"
        if flying then
            nm = if A.beam_was and A.fly_clip == "hover" and A.have.beamair then "beamair" else A.fly_clip
        elseif A.beam_was and A.have.beam then
            nm = "beam"
        elseif A.have.salute and A.have.salutehold then
            if A.cur == "beam" then
                A.salute_at, A.struck = clock - 1.2, true -- from the beam straight back overhead
            elseif A.cur ~= "salute" and A.cur ~= "salutehold" then
                A.salute_at = clock
                A.struck = false
            end
            nm = if clock - A.salute_at < 1.0 then "salute" else "salutehold"
        end
        if A.base(ped, nm) then
            pose_ok = true
            return
        end
    end
    if motion.id then
        pose_ok=true
        if not flying then animate_motion(dt,0.6+0.4*charge,0,0,0) end
        return
    end
    if pose_anim ~= nil then
        pose_check -= dt
        if pose_check <= 0 then
            pose_check = 0.3
            local a = pose_anim :: { number }
            local ok_p, p = call("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", ped, a[1], a[2], 1)
            if ok_p and p == true then
                pose_ok = true
                pose_check = 0.8
            else
                pose_ok = false
                call("STREAMING::REQUEST_ANIM_DICT", "u32->", a[1])
                local ok_l, loaded = call("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", a[1])
                if ok_l and loaded == true then
                    if not motion.clip and vise.anim and vise.anim.play then
                        local ok,result=pcall(vise.anim.play,ped,a[1],a[2],{loop=true,rate=1,blend_in=0.18,blend_out=0.16,upper_body=true,secondary=true,timeout=1})
                        motion.clip=ok and result~=nil and result~=false
                        vise.log("thor: pose clip via vise.anim.play -> "..tostring(ok).." "..(if type(result)=="table" then tostring(result.status) else tostring(result)))
                    else
                        -- vise.anim.play didn't get it running by the last check: the full-body
                        -- layout the summoning uses (the one seen working in game)
                        play_anim(ped, a[1], a[2], true)
                        if not fx_state.fallback_logged then
                            fx_state.fallback_logged = true
                            vise.log("thor: pose clip not playing yet, sent the summoning's own layout")
                        end
                    end
                elseif not fx_state.dict_logged then
                    fx_state.dict_logged = true
                    vise.log("thor: pose clip's dictionary isn't loaded yet")
                end
            end
        end
    end
end

local function pose_off(ped: string?)
    fx_state.A.base(ped, nil)
    clear_motion()
    if motion.clip and ped and pose_anim and vise.anim and vise.anim.stop then
        pcall(vise.anim.stop,ped,pose_anim[1],pose_anim[2],0.16)
    end
    motion.clip=false
    if ped ~= nil then
        if pose_anim ~= nil then
            call("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", ped, (pose_anim :: { number })[1], (pose_anim :: { number })[2], -4.0)
        end
        if pose_frozen then
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, false)
        end
    end
    pose_anim = nil
    pose_frozen = false
    pose_ok = false
end

-- ---------------------------------------------------------------- flight
-- You are frozen in the pose and moved along where you look. The game never sees you falling,
-- so no skydive, no parachute, no ragdoll. Arms up + the body leaning into the flight.
local function fly_stop(ped: string?)
    if flying and ped ~= nil then
        pose_off(ped)
        local _fx, _fy, _fz, yaw = cam_forward()
        call("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", ped, 0.0, 0.0, heading_rad(yaw), ROT_ORDER_ZYX, true)
    end
    flying = false
    diving = false
    fly_speed = FLY_MIN
    hud.speed = 0
    hud.diving = false
end

local function fly_land(ped: string, x: number, y: number, z: number, hard: number, why: string)
    fly_stop(ped)
    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, x, y, z, false, false, false, 0.0)
    call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", ped, 0.0, 0.0, 0.0)
    was_airborne = false
    was_flying = false
    air_peak = 0
    if hard > 0 then
        bind_motion(ped)
        motion.recovery=0.36
        thunder_slam(ped, hard, why)
        if hard >= 0.9 then
            slowmo(0.35, 0.4)
            chain_bolt(ped, x, y, z - 0.9, math.clamp(hard - 0.6, 0.3, 1.0), nil)
        end
        fx_state.A.land_start(ped, x, y, z)
    else
        vise.log("thor: landed (" .. why .. ")")
        -- a normal landing: feet first. The clip starts at its contact frame, so the touch-down
        -- shake and dust light are right now.
        fx_state.A.land_start(ped, x, y, z, "arrival")
        if fx_state.A.landing ~= nil then
            shake(false, 0.3)
            light(x, y, z - 0.85, 150, 190, 255, 3.5, 45.0)
        end
    end
end

local function fly_start(ped: string)
    local px, py, pz = pos_of(ped)
    if px == nil then
        return
    end
    fly_pos = { px :: number, py :: number, pz :: number }
    fly_origin = { px :: number, py :: number, (pz :: number) - 0.95 }
    liftoff_t = 0.0
    forced_down = false
    space_prev = true
    space_t = 1.0
    fly_dir = { 0.0, 0.0, 1.0 }
    local _, _, _, heading = cam_forward()
    steering.yaw, steering.bank, steering.elevation = heading, 0, math.pi/2
    motion.yaw,motion.pitch,motion.roll=heading,0,0
    motion.diveTime,motion.hover=0,0
    fx_state.riseAt = nil
    do
        local A = fx_state.A
        A.going, A.go_at, A.stop_at = true, clock, -10.0
        A.fly_clip = if A.have.launch then "launch" else "fly"
        A.whirl_until = clock + 0.4 -- one whip round of the hammer and it takes him with it
    end
    fly_age = 0.0
    fly_speed = FLY_MIN
    flying = true
    diving = false
    boomed = false
    fx_state.V.say("flight", 240, 1.6)
    vise.log("thor: FLIGHT (frozen pose, moved along the camera)")
end

-- Small world lights at the eye sockets. SKEL_Head axes measured in the supplied rig.
fx_state.eyeTick = function(ped: string)
    local peak = (thor_t >= THOR_LAUNCH - 0.45) or thor_flash_t > 0 or ult_left > 0
    local energy = if peak then 1.0 elseif flying or charge > 0 or fx_state.A.cast then 0.72 else 0.19
    local pulse = 0.81 + 0.12*math.sin(clock*13) + 0.07*math.sin(clock*27)
    for _,side in {-1,1} do
        local ok,x,y,z = call("PED::GET_PED_BONE_COORDS","h,i32,v3->v3",ped,0x796E,0.049,0.112,side*0.032)
        if ok and type(x)=="number" and type(y)=="number" and type(z)=="number" and (x~=0 or y~=0 or z~=0) then
            light(x,y,z,90,182,255,0.075+0.035*energy,energy*pulse*EYE_GLOW_POWER)
        end
    end
end

-- Aura électrique autour du corps : lumières dynamiques et arcs intermittents.
fx_state.auraTick = function(ped: string)
    if not thor_on then return end
    local x, y, z = pos_of(ped)
    if x == nil then return end
    local pulse = 0.78 + 0.22 * math.sin(clock * 8.5)
    local intensity = AURA_POWER * pulse * (if flying or charge > 0 then 1.35 else 1.0)
    local radius = AURA_RADIUS
    local c = fx_state.tint()
    local r, g, b = math.floor(255*c[2]), math.floor(255*c[3]), math.floor(255*c[4])

    -- Trois halos verticaux donnent du volume à l'aura sans créer d'objet permanent.
    light(x, y, z + 0.35, r, g, b, radius, 5.0 * intensity)
    light(x, y, z + 0.95, r, g, b, radius * 0.82, 7.0 * intensity)
    light(x, y, z + 1.55, r, g, b, radius * 0.62, 5.5 * intensity)

    -- Quelques arcs entre les mains et le torse, à intervalle limité pour éviter
    -- de surcharger la liste des effets à chaque image.
    if false then -- (arcs du corps retires : l'eclair reste sur le marteau)
        fx_state.auraArcAt = clock
        local hx, hy, hz = hand(ped, HAND_R, x, y, z)
        local lx, ly, lz = hand(ped, HAND_L, x, y, z)
        local jitter = 0.18 + math.random() * 0.28
        add_arc({
            { x, y, z + 0.85 },
            { x + (hx-x)*0.45 + (math.random()-0.5)*jitter,
              y + (hy-y)*0.45 + (math.random()-0.5)*jitter, z + 1.15 },
            { hx, hy, hz },
        }, 0.18)
        add_arc({
            { x, y, z + 0.9 },
            { x + (lx-x)*0.5 + (math.random()-0.5)*jitter,
              y + (ly-y)*0.5 + (math.random()-0.5)*jitter, z + 1.2 },
            { lx, ly, lz },
        }, 0.18)
    end
end

-- Walk the native discharge up the trailing edge, following actual climb direction.
fx_state.riseTick = function(ped: string,x: number,y: number,z: number,dx: number,dy: number,dz: number,boost: boolean)
    if diving or not (fly_age < LIFTOFF_SECONDS or (boost and dz > 0.48 and fly_speed > 20)) then
        fx_state.riseAt = nil
        return
    end
    if not fx_state.riseAt then
        fx_state.riseAt = clock
        fx_state.riseBeat = -1
    end
    local elapsed = clock-fx_state.riseAt
    local phase = (elapsed*2.4)%1
    local hx,hy,hz = hand(ped,HAND_R,x,y,z)
    -- At launch the existing storm already fires at ground level.
    if fly_age >= LIFTOFF_SECONDS then
        local beat = math.floor(elapsed/0.18)
        if beat ~= fx_state.riseBeat and (beat < 3 or beat%7==0) then
            fx_state.riseBeat = beat
            local trail = 8 - 2.1*(beat%3)
            strike(x-dx*trail,y-dy*trail,z-math.max(0.7,dz)*trail)
        end
    end
    local fall = 1-phase
    local angle = elapsed*15
    local reach = math.min(6,1.6+fly_speed*0.045)
    for j=0,2 do
        local u = math.min(1,fall+j*0.075)
        local radius = 0.35*u
        light(hx-dx*u*reach+radius*math.cos(angle-j),hy-dy*u*reach+radius*math.sin(angle-j),
            hz-math.max(0.8,dz)*u*reach,95,177,255,1.45,14/(j+1))
    end
    light(hx,hy,hz,142,210,255,1.2,6+13*phase)
end

local function fly_tick(ped: string, dt: number, space: boolean, sprint: boolean, dive_press: boolean)
    fly_age += dt
    pose_on(ped, dt)
    local fx, fy, fz, yaw = cam_forward()
    local x, y, z = fly_pos[1], fly_pos[2], fly_pos[3]
    -- the lightning that holds you up runs down (faster when you boost)
    if not diving then
        fly_energy = if fx_state.C.endless then 1.0 else math.max(0.0, fly_energy - dt / FLY_SECONDS * (if space and sprint then 1.55 elseif space then 1.0 else 0.45))
    end
    local function start_dive(ddx: number, ddy: number, ddz: number, drop: number, why: string)
        diving = true
        motion.entrySpeed=math.clamp(fly_speed,16,DIVE_SPEED)
        dive_dir = { ddx, ddy, ddz }
        fx_state.A.dive_on = nil
        dive_height = math.max(1.0, drop)
        flash()
        vise.log(string.format("thor: METEOR DIVE (%s) from %.0f m up", why, dive_height))
    end
    local function height_now(): number
        local ok_h, h = call("ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND", "h,b->f32", ped, false)
        if ok_h and type(h) == "number" and h == h and h > 0 and h < 5000 then
            return h
        end
        return 20.0
    end
    -- TAP SPACE (after the take-off) = straight down
    local tapped = false
    if space then
        space_t = if space_prev then space_t + dt else 0.0
    elseif space_prev then
        tapped = space_t < TAP_SPACE and fly_age > 1.0
    end
    space_prev = space
    if not diving then
        if fly_energy <= 0 then
            forced_down = true
            objective_line("The lightning lets go.", 3)
            start_dive(0.0, 0.0, -1.0, height_now(), "out of lightning")
        elseif tapped then
            start_dive(0.0, 0.0, -1.0, height_now(), "straight down")
        elseif dive_press then
            -- CLICK: you charge into the spot on the ground you're looking at (only the ground:
            -- looking level or up does nothing)
            local T = fx_state.T
            local lx, ly, lz = T.x - x, T.y - y, T.z - z
            local ll = math.sqrt(lx * lx + ly * ly + lz * lz)
            if T.h ~= nil and ll > 3 and lz < -2 then
                start_dive(lx / ll, ly / ll, lz / ll, -lz, "onto the one you locked")
                fx_state.A.dive_on = T.h
            elseif fz < -0.1 then
                local gx, gy, gz, hit = probe(ped, x + fx * 1.5, y + fy * 1.5, z + fz * 1.5, x + fx * 600.0, y + fy * 600.0, z + fz * 600.0)
                if hit or probe_broken then
                    local ddx, ddy, ddz = gx - x, gy - y, gz - z
                    local l = math.sqrt(ddx * ddx + ddy * ddy + ddz * ddz)
                    if l > 1.0 then
                        start_dive(ddx / l, ddy / l, ddz / l, z - gz, "charging at the ground you look at")
                    end
                end
            end
        end
    end
    -- A short Space tap from hover must not start a forward launch.
    local thrust=space and (fly_age<=1 or space_t>=TAP_SPACE or sprint or fly_speed>4)
    local dx, dy, dz = fly_dir[1], fly_dir[2], fly_dir[3]
    if diving then
        do
            local on = fx_state.A.dive_on
            local tx, ty, tz = nil, nil, nil
            if on ~= nil and vise.native.handle_valid(on) then
                tx, ty, tz = pos_of(on)
            end
            if tx ~= nil then
                local lx, ly, lz = tx - x, (ty :: number) - y, (tz :: number) - 0.6 - z
                local ll = math.sqrt(lx * lx + ly * ly + lz * lz)
                if ll > 6 and lz < -1.5 then
                    dive_dir = { lx / ll, ly / ll, lz / ll }
                else
                    fx_state.A.dive_on = nil
                end
            end
        end
        dx, dy, dz = dive_dir[1], dive_dir[2], dive_dir[3]
        motion.diveTime+=dt
        local top=if forced_down then 34 else DIVE_SPEED
        local windup=math.clamp(motion.diveTime/0.36,0,1)
        fly_speed=if forced_down then top else motion.entrySpeed+(top-motion.entrySpeed)*windup*windup*(3-2*windup)
    elseif thrust then
        local top = (if sprint then FLY_BOOST else FLY_MAX) * fx_state.C.speed
        if fly_speed < top then
            fly_speed = math.min(top, fly_speed + FLY_RAMP * (if sprint then 2.4 else 1.0) * dt)
        else
            fly_speed = math.max(top, fly_speed - FLY_RAMP * 1.5 * dt)
        end
        -- Wrap camera turns across +/- pi and ease pitch out of the initial climb.
        local turn = (yaw-steering.yaw+math.pi)%TWO_PI-math.pi
        local response = 1-math.exp(-dt*(if fly_age<0.45 then 16 elseif sprint then 9 else 13))
        steering.yaw += turn*response
        local bank = math.clamp(-turn*2.6,-0.95,0.95)*math.min(1,fly_speed/50)
        steering.bank += (bank-steering.bank)*(1-math.exp(-dt*7))
        local lift = math.max(0,1-fly_age/0.32)^2
        local target = math.asin(math.clamp(fz,-1,1))
        target += (math.pi/2-target)*lift
        steering.elevation += (target-steering.elevation)*response
        local c = math.cos(steering.elevation)
        dx,dy,dz = -math.sin(steering.yaw)*c, math.cos(steering.yaw)*c, math.sin(steering.elevation)
    else
        fly_speed = math.max(0, (fly_speed+10)*math.exp(-5.5*dt)-10)
        steering.bank *= math.exp(-9*dt)
        if fly_speed < 4 then
            steering.yaw = yaw
            steering.elevation = math.asin(math.clamp(fz,-1,1))
        end
    end
    fly_dir = { dx, dy, dz }
    local step = fly_speed * dt
    if step > 0.0005 then
        local nx, ny, nz = x + dx * step, y + dy * step, z + dz * step
        local hx, hy, hz, hit = probe(ped, x, y, z, nx + dx * 1.4, ny + dy * 1.4, nz + dz * 1.4)
        if not hit and probe_broken and dz < -0.2 then
            -- no probe in this build: land by the height reading
            local ok_h, h = call("ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND", "h,b->f32", ped, false)
            if ok_h and type(h) == "number" and h == h and h >= 0 and h < 1.4 - dz*step then
                hx, hy, hz, hit = x, y, z - h, true
            end
        end
        if hit then
            if diving or dz < -0.25 then
                -- the ground (or a roof) under you: land on it
                local hard = 0.0
                local why = "flew down"
                if forced_down then
                    hard = 0.6
                    why = "the lightning let go"
                elseif diving then
                    hard = math.clamp(0.8 + dive_height / 45.0, 0.8, 1.7)
                    why = "meteor dive from " .. math.floor(dive_height) .. " m"
                elseif fly_speed > 30.0 then
                    hard = 0.7
                    why = "came in fast"
                end
                fly_land(ped, hx, hy, hz + 1.0, hard, why)
                return
            end
            fly_speed = 0.0 -- a wall: stop in front of it
            nx, ny, nz = x, y, z
        end
        if fly_speed >= BOOM_SPEED then
            add_arc({{x,y,z}, {nx,ny,nz}}, 0.105)
        end
        x, y, z = nx, ny, nz
        fly_pos = { x, y, z }
    end
    -- Face the actual travel direction. Blend toward the camera as we stop.
    local lean=math.clamp(fly_speed/FLY_MAX,0,1)
    local targetYaw=if thrust or fly_speed>8 then steering.yaw else yaw
    local elev=math.asin(math.clamp(dz,-1,1))
    local targetPitch=math.clamp(elev-math.pi/2,-1.43,0)*lean
    local brake=not thrust and not diving
    if diving then
        local plunge=dz>-0.93 and not forced_down
        targetPitch=if plunge then math.max(-2.18,elev-math.pi/2) else -0.18
        targetYaw=if plunge then math.atan2(-dx,dy) else motion.yaw
    elseif brake then
        targetPitch=0.14*math.min(1,fly_speed/15)
    end
    do
        -- which of Astra's clips the air wants: laid out flat while you travel or plunge,
        -- hanging upright while you hover or drop straight down
        local A = fx_state.A
        local plunge = diving and dz > -0.93 and not forced_down
        -- thrown up by the hammer (launch) -> flat out behind it (fly) -> legs swing through (stop) -> hover
        local go = plunge or (not diving and (thrust or fly_speed > 30))
        if go and not A.going then
            A.going, A.go_at = true, clock
        elseif not go and A.going then
            A.going = false
            A.stop_at = if clock - (A.go_at or 0) > 0.55 and not diving then clock else -10.0
        end
        local since = clock - (A.go_at or 0)
        if go then
            A.fly_clip = if A.have.launch and since < 1.2 then "launch" else "fly"
        else
            A.fly_clip = if A.have.stop and clock - (A.stop_at or -10) < 1.3 then "stop" else "hover"
        end
        if (A.cur == "fly" or A.cur == "launch") and (A.mode or A.probe) ~= 3 then
            -- those clips lay the body out flat, head first: only tip the nose up or down along
            -- the way you travel, as far as the launch has laid him out
            local laid = if A.cur == "fly" then 1 else math.clamp((since - 0.2) / 0.55, 0, 1)
            targetPitch = math.clamp(elev, -1.5, 1.5) * laid
        end
    end
    local blend=1-math.exp(-dt*(if diving then 16 else 10))
    motion.pitch+=(targetPitch-motion.pitch)*blend
    motion.roll+=((if diving then 0 else steering.bank*lean)-motion.roll)*blend
    motion.yaw+=((targetYaw-motion.yaw+math.pi)%TWO_PI-math.pi)*blend
    local hover=if brake then 1-math.min(1,fly_speed/12) else 0
    motion.hover+=(hover-motion.hover)*(1-math.exp(-dt*6))
    local bob=motion.hover*0.115*math.sin(fly_age*3.4)
    local pitch=PITCH_SIGN*motion.pitch
    -- How you are moved decides whether the arms-up clip survives: in game the clip never showed
    -- as playing in flight (it does in the summoning, where you are frozen but not moved). So each
    -- way of moving you is tried for a moment, the first one the clip stays on with is kept for good.
    local way = fx_state.way or fx_state.probe
    if way == 2 then
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, x, y, z+bob, true, true, true, 0.0)
    elseif way == 4 then
        call("ENTITY::_SET_ENTITY_COORDS_AND_HEADING_NO_OFFSET", "h,v3,f32,b,b,f32->", ped, x, y, z+bob, heading_rad(motion.yaw), false, false, 0.0)
    else
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, x, y, z+bob, false, false, false, 0.0)
    end
    if way == 3 then
        call("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, heading_rad(motion.yaw))
    elseif way ~= 4 then
        call("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", ped, pitch, motion.roll, heading_rad(motion.yaw), ROT_ORDER_ZYX, true)
    end
    if fx_state.way == nil and not diving and pose_anim ~= nil and not motion.id and fx_state.A.cur == nil then
        local a = pose_anim :: { number }
        fx_state.probe_t += dt
        if fx_state.probe_t > 0.6 then
            local on = false
            for _, flag in { 0, 1, 2, 3 } do
                local ok_p, p = call("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", ped, a[1], a[2], flag)
                if ok_p and p == true then
                    on = true
                end
            end
            if on then
                fx_state.way = fx_state.probe
                vise.storage.set("fly_way", fx_state.way)
                vise.log("thor: the arms-up clip STAYS ON in flight with way " .. fx_state.probe .. " (" .. fx_state.ways[fx_state.probe] .. "); kept")
            elseif fx_state.probe_t > 1.6 then
                vise.log("thor: flight clip did not hold with way " .. fx_state.probe .. " (" .. fx_state.ways[fx_state.probe] .. ")")
                fx_state.probe = fx_state.probe % #fx_state.ways + 1
                fx_state.probe_t = 0.0
                fx_state.round += 1
                if fx_state.probe == 5 and vise.anim and vise.anim.play then
                    local ok,result=pcall(vise.anim.play,ped,a[1],a[2],{loop=true,rate=1,blend_in=0.15,movable=true,timeout=1})
                    vise.log("thor: way 5 clip via vise.anim.play movable -> "..tostring(ok).." "..(if type(result)=="table" then tostring(result.status) else tostring(result)))
                else
                    play_anim(ped, a[1], a[2], true)
                end
                if fx_state.round == #fx_state.ways then
                    vise.log("thor: NONE of the " .. #fx_state.ways .. " ways kept the clip on in flight")
                end
            end
        end
    end
    local tuck=if diving then math.max(0,1-motion.diveTime*5) else math.max(motion.hover,math.max(0,1-fly_age*2.5))
    local reach=if diving and dz< -0.93 then 0.05 elseif brake then 0.09 else 0.86+0.14*lean
    animate_motion(dt,reach,tuck,math.clamp(-motion.pitch,0,1),0)
    if fly_logged and not fx_state.logged2 and fly_age > 2.5 and pose_anim ~= nil then
        fx_state.logged2 = true
        local a = pose_anim :: { number }
        local r = {}
        for _, flag in { 0, 1, 2, 3 } do
            local ok_p, p = call("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", ped, a[1], a[2], flag)
            table.insert(r, flag .. "=" .. tostring(ok_p and p))
        end
        vise.log("thor: 2.5 s into the flight, is the arms-up clip on the body? (by check type) " .. table.concat(r, " ") .. ", joints " .. tostring(motion.id ~= nil))
    end
    if not fly_logged and fly_age > 0.55 then
        fly_logged = true
        local ok_r, rx, ry, rz = call("ENTITY::GET_ENTITY_ROTATION", "h,i32->v3", ped, ROT_ORDER_ZYX)
        vise.log(string.format("thor: flight pose %s, pitch sent %.2f, rotation reads %s %s %s", if motion.id then "joint overrides" elseif pose_ok then "clip playing" else "NOT playing", pitch, tostring(ok_r and rx), tostring(ry), tostring(rz)))
    end
    fx_state.riseTick(ped,x,y,z,dx,dy,dz,thrust and sprint)
    -- TAKE-OFF: real lightning builds up all around where you stood, closing in, then the sky
    -- calms down once you're up. No screen shake on this one.
    if fly_age < LIFTOFF_SECONDS and not diving then
        liftoff_t -= dt
        if liftoff_t <= 0 then
            liftoff_t = 0.09
            local f = fly_age / LIFTOFF_SECONDS
            local ox, oy, oz = fly_origin[1], fly_origin[2], fly_origin[3]
            for _ = 1, 2 do
                local a = math.random() * TWO_PI
                local r = 9.0 - 6.5 * f + math.random() * 1.5
                local sx, sy = ox + math.cos(a) * r, oy + math.sin(a) * r
                strike(sx, sy, oz)
                add_arc({ { sx, sy, oz + 0.2 }, { (sx + x) / 2, (sy + y) / 2, (oz + z) / 2 + 0.6 }, { x, y, z } }, 0.22)
            end
            light(ox, oy, oz + 1.0, 120, 175, 255, 9.0, 60.0 + 80.0 * f)
        end
    elseif not diving and fly_speed>24 then
        -- Short arcs shedding from the leading hand follow the turn.
        hold_fx_t-=dt
        if hold_fx_t<=0 then
            hold_fx_t=0.065
            local hx,hy,hz=hand(ped,HAND_R,x,y,z)
            local len=math.min(7,fly_speed*0.065)
            add_arc({{hx,hy,hz},{hx-dx*len*0.45+dy*0.23,hy-dy*len*0.45-dx*0.23,hz-dz*len*0.45+0.12},
                {hx-dx*len,hy-dy*len,hz-dz*len}},0.10)
        end
    elseif not diving then
        -- the lightning holding you up: arcs reaching down from you, weaker and stuttering as
        -- the meter runs out
        hold_fx_t -= dt
        if hold_fx_t <= 0 then
            hold_fx_t = if fly_energy < 0.25 then 0.05 + math.random() * 0.25 else 0.12
            local a = math.random() * TWO_PI
            local r = 0.8 + math.random() * 1.6
            add_arc({ { x, y, z - 0.6 }, { x + math.cos(a) * r * 0.5, y + math.sin(a) * r * 0.5, z - 1.8 }, { x + math.cos(a) * r, y + math.sin(a) * r, z - 3.0 - math.random() * 1.5 } }, 0.16)
        end
        local glow = if fly_energy < 0.25 then (if math.random() < 0.5 then 0.0 else 1.0) else 1.0
        light(x, y, z - 1.4, 110, 170, 255, 4.5, (18.0 + 30.0 * fly_energy) * glow)
    end

    if not diving and space and sprint and not boomed and fly_speed >= BOOM_SPEED then
        boomed = true -- sonic boom: the sky cracks behind you
        strike(x - dx * 6, y - dy * 6, z - dz * 6)
        explode(x - dx * 4, y - dy * 4, z - dz * 4, EXP_GRENADE, 1.6, true, 0.5)
        flash()
        shake(true, 0.9)
        thor_flash_t = 0.12
    elseif fly_speed < BOOM_SPEED - 8 then
        boomed = false
    end
    hud.speed = fly_speed
    hud.diving = diving
end

-- ---------------------------------------------------------------- the summoning
-- Jason's temporary storm kit. Keep the original streamed for immediate restoration.
local kit = {owner=nil, saved=nil, storm=nil, restore=nil, worn=false, timer=0.0} :: any
local function accepted(n, sig, ...)
    local ok, result = call(n, sig, ...)
    return ok and result == true
end

local function release_kit(ped: string?)
    if kit.worn and ped and kit.owner == ped then
        local restored = accepted("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED","h,h,b->b",ped,kit.restore,false)
        vise.log("thor: original clothes restored " .. tostring(restored))
    end
    for _,key in {"storm","saved"} do
        if kit[key] then
            call("MISC::_RELEASE_OUTFIT_COLLECTION","u32->",kit[key])
            kit[key] = nil
        end
    end
    kit.owner, kit.restore, kit.worn = nil, nil, false
end

local function prepare_kit(ped: string)
    local ok,model = call("ENTITY::GET_ENTITY_MODEL","h->u64",ped)
    if not ok or type(model) ~= "string" or string.lower(model) ~= "0xfbf1dae41545b75d" then
        vise.log("thor: keeping clothes for model "..tostring(model))
        return
    end
    kit.owner, kit.timer = ped, 0
    for _,key in {"saved","storm"} do
        local valid,c = call("MISC::_REQUEST_OUTFIT_COLLECTION","->u32")
        if not valid or type(c) ~= "number" or c%65536 == 65535 then
            release_kit(ped)
            return
        end
        kit[key] = c
        if not (accepted("MISC::_COPY_PED_OUTFIT_TO_COLLECTION","h,u32->b",ped,c)
            or accepted("MISC::_COPY_APPEARANCE_OF_PED_TO_OUTFIT_COLLECTION","h,u32->b",ped,c)) then
            release_kit(ped)
            return
        end
    end
    local count = 0
    for _,pair in {
        "0x44e21c902eb4cf52", -- black tactical shirt
        "0x3b218482fffc9516", -- black tactical trousers
        "0x44e21c907b3dc03d", -- black tactical gloves
        "0x44e21c900284d4c7", -- crimson boots
    } do
        if accepted("MISC::_INSERT_OUTFIT_COLLECTION_ITEM","u32,u64->b",kit.storm,pair)
            or accepted("MISC::_INSERT_OUTFIT_COLLECTION_ITEM","u32,u64->b",kit.storm,"0x00000000"..string.sub(pair,-8)) then
            count += 1
        end
    end
    local vest = accepted("MISC::_INSERT_OUTFIT_COLLECTION_ITEM","u32,u64->b",kit.storm,"0x00000000ad72fb7e")
    local ready = count >= 3 and accepted("VISE::_LOAD_OUTFIT_COLLECTION","i32->b",kit.saved)
        and accepted("VISE::_LOAD_OUTFIT_COLLECTION","i32->b",kit.storm)
    vise.log(string.format("thor: storm gear %d/4 vest %s loading %s",count,tostring(vest),tostring(ready)))
    if not ready then release_kit(ped) end
end

local function wear_kit(ped: string, dt: number)
    if kit.owner ~= ped or kit.worn then return end
    kit.timer -= dt
    if kit.timer > 0 then return end
    kit.timer = 0.08
    local function loaded(c)
        local ok,h = call("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION","i32->h",c)
        if ok and type(h) == "string" and accepted("MISC::_HAS_OUTFIT_REQUEST_LOADED","h->b",h) then return h end
        return nil
    end
    kit.restore = loaded(kit.saved)
    local outfit = loaded(kit.storm)
    if kit.restore and outfit then
        kit.worn = accepted("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED","h,h,b->b",ped,outfit,false)
        vise.log("thor: storm gear applied "..tostring(kit.worn))
        if not kit.worn then release_kit(ped) end
    end
end

local function end_summon(ped: string?)
    if ped ~= nil then
        if thor_anim ~= nil then
            call("TASK::STOP_ANIM_TASK", "h,u32,u32,f32->", ped, thor_anim[1], thor_anim[2], -4.0)
        end
        if thor_frozen then
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, false)
        end
    end
    thor_anim = nil
    thor_frozen = false
end

-- Eclair permanent des desactive : plus de lumiere ni d'arc visibles sur les mains.
local function hands_hud(ped: string, power: number)
    hud.hands_ok = false
    hud.power = power
end

-- Lets go of everything. full = also drop the thunder itself.
-- The visible hammer is independent of the inventory weapon during a custom throw.
vise.events.on("thor:gripReady", function()
    fx_state.A.grip_at = clock
end)
fx_state.A.catchProp = function(sound: boolean)
    local A = fx_state.A
    if A.cast then
        A.cast = nil
        vise.events.emit("thor:projectile", { active = false })
        if sound then fx_state.S.play("catch") end
    end
    A.charging = false
end
-- the hammer going round on its strap: thor_hammer turns the model, the clip holds the arm up
fx_state.A.whirlTick = function(ped: string, dt: number, want: boolean)
    local A = fx_state.A
    local arm = want and A.have.whirl
    if want then
        if not A.whirling then
            A.whirling, A.whirl_t, A.whirl_a, A.whirl_s = true, 0.0, 0.0, 0.0
            if arm and not flying then
                local o: any = { loop = true, rate = 1, blend_in = 0.12, blend_out = 0.12, auto_request = true, timeout = 1, upper_body = true, secondary = true }
                A.whirl_arm = pcall(vise.anim.play, ped, A.dict.whirl, A.clip.whirl, o)
            end
        end
        A.whirl_t += dt
        A.whirl_s -= dt
        if A.whirl_s <= 0 then
            A.whirl_s = 1.45
            fx_state.S.play("whirl")
        end
        local k = math.min(1, A.whirl_t / THROW_HOLD_FULL)
        A.whirl_a += dt * TWO_PI * (2.6 + 3.6 * k) * (if flying then 1.6 else 1)
        vise.events.emit("thor:whirl", { angle = A.whirl_a })
        local px, py, pz = pos_of(ped)
        if px ~= nil then
            local x, y, z = hand(ped, HAND_R, px, py :: number, pz :: number)
            local c, s = math.cos(A.whirl_a) * 0.45, math.sin(A.whirl_a) * 0.45
            light(x + c, y + s, z + 0.1, 130, 190, 255, 1.6 + 2.4 * k, 10 + 55 * k)
            A.whirl_f = (A.whirl_f or 0) - dt
            if k > 0.35 and A.whirl_f <= 0 then
                A.whirl_f = 0.1 - 0.05 * k
                local b = A.whirl_a - 1.2
                add_arc({ { x + math.cos(b) * 0.5, y + math.sin(b) * 0.5, z + 0.1 }, { x + c * 1.4, y + s * 1.4, z + 0.2 } }, 0.09)
                if k >= 1 and math.random() < 0.12 then
                    local a = math.random() * TWO_PI
                    strike(px + math.cos(a) * 9, (py :: number) + math.sin(a) * 9, pz :: number)
                end
            end
        end
    elseif A.whirling then
        A.whirling = false
        if A.whirl_arm then
            A.whirl_arm = false
            A.whirl_off = clock + 0.1 -- the throw takes over first
        end
        vise.events.emit("thor:whirl", {})
    end
    if A.whirl_off and clock >= A.whirl_off then
        A.whirl_off = nil
        if not A.whirl_arm then
            pcall(vise.anim.stop, ped, A.dict.whirl, A.clip.whirl, 0.15)
        end
    end
end
-- someone the hammer has not been to yet, near where it just hit
fx_state.A.nextOne = function(ped: string, c: any): any
    for _, t in targets_near(ped, c.x, c.y, c.z, 24) do
        if not t.veh and not c.seen[t.h] then
            local ok, dead = call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", t.h, true)
            local ok_p, me = call("PED::IS_PED_A_PLAYER", "h->b", t.h)
            if not (ok and dead == true) and not (ok_p and me == true) then
                return t.h
            end
        end
    end
    return nil
end
fx_state.A.castTick = function(ped: string, dt: number)
    local A = fx_state.A
    local c = A.cast
    if not c then return end
    local px, py, pz = pos_of(ped)
    if not px or not hammer_name or real_active or clock - c.start > 9 then
        A.catchProp(false)
        return
    end
    local hx,hy,hz = hand(ped,HAND_R,px,py :: number,pz :: number)
    -- Grand menage : toutes les 0.15 s, balayage des ennemis devant, autour et
    -- derriere le marteau ET Thor (80 m chacun). Chaque cible est frappee a
    -- nouveau toutes les 0.6 s tant qu'elle reste dans la zone. Le balayage
    -- alimente aussi les boitiers de verrouillage du HUD.
    if c.x then
        c.sweepT = (c.sweepT or 0) - dt
        if c.sweepT <= 0 then
            c.sweepT = 0.15
            c.cool = c.cool or {}
            local lt = {}
            local done = {}
            local swept = 0
            for _, ctr in { { c.x, c.y, c.z }, { px, py, pz } } do
                for _, t in targets_near(ped, ctr[1], ctr[2], ctr[3], 80.0) do
                    if t.h ~= ped and vise.native.handle_valid(t.h) and not done[t.h] then
                        done[t.h] = true
                        table.insert(lt, t.h)
                        if swept < 10 and (c.cool[t.h] or -9) + 0.6 <= clock then
                            c.cool[t.h] = clock
                            swept += 1
                            add_arc({ { c.x, c.y, c.z }, { t.x, t.y, t.z + 0.6 } }, 0.13)
                            explode(t.x, t.y, t.z, EXP_GRENADE, 0.6, false, 0.05)
                            local sdx, sdy = t.x - px, t.y - py
                            local sd = math.max(0.5, math.sqrt(sdx * sdx + sdy * sdy))
                            fx_state.push_alive(t.h, t.veh, sdx / sd * 20, sdy / sd * 20, 6)
                        end
                    end
                end
            end
            fx_state.lockTargets = lt
        end
    end
    if not c.x then
        if clock - c.start < c.wait then return end
        c.x,c.y,c.z = hx,hy,hz
        local dx,dy,dz,yaw = cam_forward()
        c.dx,c.dy,c.dz,c.yaw = dx,dy,dz,yaw
        -- Lancer en l'air (visée haute) : le marteau s'envole puis déclenche une
        -- dévastation autour de Thor ; nombre, dégâts et rayon dépendent de la jauge.
        if dz > 0.5 then
            after(0.5, function(p) fx_state.air_blast(p) end)
        end
        c.speed = (THROW_SPEED + c.power*(THROW_SPEED_FULL-THROW_SPEED)) * fx_state.pw_mult
        c.left = (THROW_RANGE + c.power*(THROW_RANGE_FULL-THROW_RANGE)) * fx_state.pw_mult
        do
            local T = fx_state.T
            local ok_c, cx, cy, cz = call("CAMERA::GET_GAMEPLAY_CAM_COORD", "->v3")
            if T.h ~= nil and T.d < c.left + 25 then
                c.goal = T.h
            elseif ok_c and type(cx) == "number" then
                local tx, ty, tz = probe(ped, cx + dx * 4, cy + dy * 4, cz + dz * 4, cx + dx * c.left, cy + dy * c.left, cz + dz * c.left)
                local ax, ay, az = tx - hx, ty - hy, tz - hz
                local far = math.sqrt(ax * ax + ay * ay + az * az)
                if far > 2.5 and (ax * dx + ay * dy + az * dz) / far > 0.5 then
                    c.dx, c.dy, c.dz, c.yaw = ax / far, ay / far, az / far, math.atan2(-ax, ay)
                end
            end
        end
        -- Le marteau poursuit les cibles successives, même après un lancer rapide.
        -- 64 correspond à la limite des entités proches lues par le helper VISE.
        c.seen, c.jumps, c.hits = {}, 64, 0
        fx_state.S.play("throw")
        vise.log("thor: hammer released" .. (if c.goal then ", locked on" else ""))
    elseif c.back then
        local u = math.clamp((clock-c.back)/c.duration,0,1)
        if not c.reach and c.duration * (1 - u) <= 0.17 and not flying and was_airborne == false and A.have.catch then
            c.reach = true
            A.once(ped, "catch", true) -- the arm goes up for it and takes the weight
        end
        if u >= 1 then
            A.catchProp(true)
            return
        end
        local k = u*(0.42+0.58*u)
        c.x,c.y,c.z = c.ax+(hx-c.ax)*k,c.ay+(hy-c.ay)*k,c.az+(hz-c.az)*k+4*u*(1-u)*math.min(3,c.duration*5)
    else
        if c.goal then
            -- on its way to the next one: it follows them
            local gx,gy,gz = pos_of(c.goal)
            if gx then
                local ax,ay,az = gx-c.x,(gy :: number)-c.y,(gz :: number)+0.25-c.z
                local far = math.max(0.01,math.sqrt(ax*ax+ay*ay+az*az))
                c.dx,c.dy,c.dz,c.left = ax/far,ay/far,az/far,far
                c.yaw = math.atan2(-ax,ay)
            else
                c.left = 0
            end
        end
        local step = math.min(c.left,dt*c.speed)
        local x,y,z,hit = probe(ped,c.x,c.y,c.z,c.x+c.dx*step,c.y+c.dy*step,c.z+c.dz*step)
        add_arc({{c.x,c.y,c.z},{x,y,z}},0.12)
        c.x,c.y,c.z = x,y,z
        c.left -= step
        if hit or c.left <= 0 then
            c.ax,c.ay,c.az,c.back = x,y,z,clock
            c.duration = math.clamp(math.sqrt((x-hx)^2+(y-hy)^2+(z-hz)^2)/95,0.24,0.85)
            if c.goal then hit = true end
            local first = c.hits == 0
            if hit and not first then
                c.hits += 1
                strike(x,y,z)
                explode(x,y,z,EXP_GRENADE,1.8*power_k()/1.5,true,0.2)
                shockwave(ped,x,y,z,5.0,34,13)
                shake(false,0.45)
                thor_flash_t = 0.07
            elseif hit then
                c.hits = 1
                chain_bolt(ped,x,y,z,0.3+0.7*c.power,nil)
                shockwave(ped,x,y,z,9+10*c.power,(28+30*c.power)*power_k()/1.5,10+10*c.power)
                thor_flash_t = 0.08+0.1*c.power
                if c.power >= 0.8 then slowmo(0.45,0.2) end
            end
            if hit and c.jumps > 0 then
                -- whoever it just hit is done with (the one it was sent to, and anyone standing right there)
                if c.goal then c.seen[c.goal] = true end
                for _,t in targets_near(ped,x,y,z,1.8) do c.seen[t.h] = true end
                c.goal = A.nextOne(ped,c)
                if c.goal then
                    c.jumps -= 1
                    c.back = nil
                    c.speed = math.max(c.speed,62)
                    c.left = 1
                    vise.log("thor: the hammer goes on to the next one ("..c.hits.." hit)")
                    return
                end
            end
            c.goal = nil
            fx_state.S.play("recall")
        end
    end
    light(c.x,c.y,c.z,130,185,255,5,70)
    vise.events.emit("thor:projectile",{active=true,x=c.x,y=c.y,z=c.z,yaw=c.yaw,spin=(clock-c.start-c.wait)*22})
end

fx_state.A.beamTick = function(ped: string, dt: number, hx: number, hy: number, hz: number, x: number, y: number, z: number)
    local A = fx_state.A
    if not A.beam_was then
        A.beam_was, A.beam_hit, A.beam_big = true, 0.0, 0.0
        fx_state.S.play("beam")
        flash()
        shake(true, 0.8)
        vise.log("thor: THE BEAM")
    end
    -- three ropes of lightning that never sit still, from the hammer to where you look
    hz += 0.35
    local len = math.sqrt((x - hx) ^ 2 + (y - hy) ^ 2 + (z - hz) ^ 2)
    local w = math.min(1.1, len * 0.05)
    for i = 1, 3 do
        local pts = { { hx, hy, hz } }
        for k = 1, 3 do
            local t = k / 4
            pts[k + 1] = { hx + (x - hx) * t + (math.random() - 0.5) * w * i, hy + (y - hy) * t + (math.random() - 0.5) * w * i, hz + (z - hz) * t + (math.random() - 0.5) * w * i }
        end
        pts[5] = { x, y, z }
        add_arc(pts, 0.05)
    end
    light(hx, hy, hz, 150, 205, 255, 8.0, 160.0)
    light(x, y, z + 0.5, 150, 205, 255, 12.0, 220.0)
    A.beam_hit -= dt
    A.beam_big -= dt
    if A.beam_hit <= 0 then
        A.beam_hit = 0.11
        explode(x, y, z, EXP_GRENADE, 0.9, true, 0.08)
        shake(false, 0.35)
        local dx, dy = (x - hx) / math.max(len, 0.1), (y - hy) / math.max(len, 0.1)
        for _, t in targets_near(ped, x, y, z, 4.0) do
            fx_state.push_alive(t.h, t.veh, dx * 16, dy * 16, 7)
        end
    end
    if A.beam_big <= 0 then
        A.beam_big = 0.45
        chain_bolt(ped, x, y, z, 0.5, { hx, hy, hz })
    end
end

-- ---------------------------------------------------------------- everyone goes up (Storm of Asgard)
fx_state.A.liftStart = function(ped: string)
    local A = fx_state.A
    local list = {}
    local px, py, pz = pos_of(ped)
    if px == nil then return end
    for _, t in targets_near(ped, px, py :: number, pz :: number, 30) do
        if #list >= 16 then break end
        local ok_m, story = call("ENTITY::IS_ENTITY_A_MISSION_ENTITY", "h->b", t.h)
        local ok_p, me = false, false
        if not t.veh then ok_p, me = call("PED::IS_PED_A_PLAYER", "h->b", t.h) end
        if not (ok_m and story == true) and not (ok_p and me == true) then
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", t.h, true)
            table.insert(list, { h = t.h, x = t.x, y = t.y, z = t.z, up = (if t.veh then 4 else 6) + math.random() * 5, wait = math.random() * 0.35 })
        end
    end
    A.lifted, A.lift_t = list, 0.0
    fx_state.S.play("lift")
    vise.log("thor: Storm of Asgard lifts " .. #list)
end
fx_state.A.liftDrop = function(smash: boolean)
    local A = fx_state.A
    local list = A.lifted
    A.lifted = nil
    if list == nil then return end
    for i, t in list do
        if vise.native.handle_valid(t.h) then
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", t.h, false)
            if smash then
                local x, y, z = pos_of(t.h)
                if x ~= nil then
                    if i <= 8 then
                        strike(x, y :: number, z :: number)
                        add_arc({ { x + 3, (y :: number) - 2, (z :: number) + 26 }, { x - 1.5, (y :: number) + 1, (z :: number) + 11 }, { x, y :: number, z :: number } }, 0.4)
                    end
                    explode(x, y :: number, (z :: number) - 0.5, EXP_GRENADE, 1.2, true, 0.1)
                end
                call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", t.h, 0.0, 0.0, -32.0)
            else
                call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", t.h, t.x, t.y, t.z, false, false, false, 0.0)
            end
        end
    end
end
-- true while they are still on their way up
fx_state.A.liftTick = function(ped: string, dt: number): boolean
    local A = fx_state.A
    if A.lifted == nil then return false end
    A.lift_t += dt
    local t0 = A.lift_t
    for i, t in A.lifted do
        if vise.native.handle_valid(t.h) then
            local k = math.clamp((t0 - t.wait) / 1.15, 0, 1)
            k = k * k * (3 - 2 * k)
            call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", t.h, t.x, t.y, t.z + t.up * k + 0.12 * math.sin(clock * 3 + i) * k, true, true, true, 0.0)
            if math.random() < 0.10 then
                add_arc({ { t.x + math.random() - 0.5, t.y + math.random() - 0.5, t.z - 0.8 }, { t.x, t.y, t.z + t.up * k } }, 0.1)
            end
        end
    end
    if t0 < 1.6 then return true end
    A.liftDrop(true)
    flash()
    shake(true, 1.6)
    thor_flash_t = 0.3
    slowmo(0.35, 0.5)
    return false
end

local function thor_reset(ped: string?)
    fx_state.T.clear()
    fx_state.A.strike, fx_state.A.toward, fx_state.A.dive_on, fx_state.A.storm_ask = nil, nil, nil, false
    fx_state.A.liftDrop(false)
    if ped ~= nil then
        fx_state.A.whirlTick(ped, 0.0, false)
        if fx_state.A.whirl_off then
            fx_state.A.whirl_off = nil
            pcall(vise.anim.stop, ped, fx_state.A.dict.whirl, fx_state.A.clip.whirl, 0.1)
        end
    end
    fx_state.A.whirl_until, fx_state.A.beam_was, hud.beam = nil, false, nil
    fx_state.A.catchProp(false)
    if ped and thor_frozen and thor_t >= THOR_LAUNCH then
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",ped,thor_start[1],thor_start[2],thor_start[3],false,false,false,0.0)
    end
    end_summon(ped)
    release_kit(ped)
    thor_cam_off(false)
    slowmo_end()
    storm(false)
    if ped ~= nil then
        if immortal_on then
            immortal(ped, false, 1.0)
        end
        if move_rate_on then
            call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", ped, 1.0)
        end
    end
    immortal_on = false
    move_rate_on = false
    thor_t = -1
    thor_on = false
    thor_hold = 0
    flying = false
    was_flying = false
    if fx_state.teleport.hidden then
        -- Thor s'est eteint en plein vol de foudre : on remet le corps a l'ecran
        local ent = fx_state.teleport.entity
        if ent ~= nil and vise.native.handle_valid(ent) then
            call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", ent, true)
        end
        fx_state.teleport.hidden = false
    end
    if fx_state.teleport.active or fx_state.teleport.scene_started then
        if fx_state.teleport.scene_started then call("STREAMING::NEW_LOAD_SCENE_STOP", "->") end
        call("STREAMING::CLEAR_FOCUS", "->")
    end
    fx_state.teleport.active = false
    fx_state.teleport.entity = nil
    fx_state.teleport.scene_started = false
    fx_state.power_meter = 0.0
    fx_state.super_t = 0.0
    hud.force = 0.0
    fx_state.divine_cd = 0.0
    fx_state.teleport_cd = 0.0
    diving = false
    charge = 0
    combo = 0
    ult_left = -1
    punch_wait = -1
    punch_buf = 0
    press_t = -1
    smash_charge = 0
    full_t = 0
    fly_stop(ped)
    pose_off(ped)
    fx_state.A.land_stop(ped)
    fx_state.A.fadeNow(ped, 0.15)
    fx_state.S.out, fx_state.S.recalled = false, false
    if ped ~= nil then
        if fx_state.A.sky then
            pcall(vise.anim.stop, ped, fx_state.A.dict.skystrike, fx_state.A.clip.skystrike, 0.2)
        end
        if fx_state.A.kneel then
            -- cancelled while kneeling: back up onto the ground
            call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, thor_start[1], thor_start[2], thor_start[3], false, false, false, 0.0)
        end
    end
    fx_state.A.sky, fx_state.A.summon_on, fx_state.A.kneel = false, false, false
    real = nil
    real_active = false
    real_begin = false
    returning.active = false
    litter = nil
    recall_from = nil
    swing_t = -1
    lmb_hold = 0
    forced_down = false
    hud.flying = false
    was_aiming = false
    aim_pt = nil
    aim_fired = false
    hammer_given = false
    lock_tries = 0
    gone_t = 0
    recall_fx = false
    fling_left = -1
    hud.smash = 0
    table.clear(jobs)
    table.clear(arcs)
    table.clear(hud_arcs)
    hud.fade = 0
    hud.flash = 0
    hud.hold = 0
    hud.hands_ok = false
    hud.bolt_ok = false
    hud.diving = false
    hud.speed = 0
    tell_state(false)
end

-- returns true while the summoning owns the player
local function thor_tick(ped: string, dt: number): boolean
    if thor_t < 0 then
        return false
    end
    local t0 = thor_t
    thor_t += dt
    local t = thor_t
    local x, y, z = thor_start[1], thor_start[2], thor_start[3]

    if t0 == 0 then
        if fx_state.C.music then
            play_sound()
        end
        fx_state.V.say("summon", 0, 0.7)
        prepare_kit(ped)
        -- La météo est désormais pilotée par la jauge (fx_state.weather_tick) : plus de forcing.
        local ok_m, male = call("PED::IS_PED_MALE", "h->b", ped)
        local pick = if ok_m and male == false then THOR_ARMS_F else THOR_ARMS_M
        call("STREAMING::REQUEST_ANIM_DICT", "u32->", pick[1])
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
        thor_frozen = true
        thor_anim = pick
        thor_anim_ok = false
        thor_anim_check = 0.0
        thor_landed = false
        thor_strike_t = 1.2
        local cfx, cfy = cam_forward()
        local l = math.max(0.01, math.sqrt(cfx * cfx + cfy * cfy))
        thor_dir = { cfx / l, cfy / l }
    end
    immortal(ped, true, dt)
    local dx, dy = thor_dir[1], thor_dir[2]
    -- the shot: from 4.5 s a low camera in front of you looking up at you, arms to the sky
    if t >= 4.5 and t0 < 4.5 then
        thor_cam_at(x + dx * 5.0, y + dy * 5.0, z + 0.35, ped, 48.0)
    end
    -- arms up once the clip is in (looped, the only way clips hold on the player); re-checked
    -- every 0.3 s until it's confirmed playing
    -- Astra's summoning: bowed on both knees, calling the storm ("summon" loop), lowered onto the
    -- knees because the clip is animated with the hips in place. If that clip (or the strike that
    -- follows it) isn't there, the old arms-up summon below runs instead.
    if t < THOR_LAUNCH then
        local A = fx_state.A
        A.summon_on = A.have.skystrike == true and A.base(ped, "summon")
        if A.summon_on and A.cur == "summon" and A.cur_ok and A.live ~= false then
            -- lowered only once the kneel is really on the body (seen in game 12/20/2026: the
            -- clip had not started and you sank into the ground standing up)
            if not A.kneel then
                A.kneel = true
                A.kneel_set = false
                A.kneel_t0 = t
            end
            -- Use the flight movement flags that preserve the active task. Once
            -- lowered, the frozen ped holds position without any more teleports.
            if not A.kneel_set then
                local k = math.min(1.0, (t - A.kneel_t0) / 0.4)
                call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, x, y, z - 0.43 * k * k * (3 - 2 * k), true, true, true, 0.0)
                A.kneel_set = k >= 1
            end
        elseif A.kneel then
            A.kneel = false
            call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, x, y, z, false, false, false, 0.0)
        end
    end
    if thor_anim ~= nil and not thor_anim_ok and t < THOR_LAUNCH and not fx_state.A.summon_on then
        thor_anim_check -= dt
        if thor_anim_check <= 0 then
            thor_anim_check = 0.3
            local a = thor_anim :: { number }
            local ok_p, p = call("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", ped, a[1], a[2], 1)
            if ok_p and p == true then
                thor_anim_ok = true
            else
                call("STREAMING::REQUEST_ANIM_DICT", "u32->", a[1])
                local ok_l, loaded = call("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", a[1])
                if ok_l and loaded == true then
                    play_anim(ped, a[1], a[2], true)
                end
            end
        end
    end

    if t < THOR_LAUNCH then
        -- charging: power climbs, the sky answers closer and faster
        local power = math.clamp(t / 5.6, 0.1, 1.0)
        hands_hud(ped, power)
        thor_strike_t -= dt
        if thor_strike_t <= 0 then
            thor_strike_t = 1.4 - 1.05 * power
            local a = math.random() * TWO_PI
            local r = 45 - 33 * power + math.random() * 8
            strike(x + math.cos(a) * r, y + math.sin(a) * r, z)
            if math.random() < power then
                flash()
            end
            shake(power > 0.7, 0.15 + 0.5 * power)
        end
        return true
    end

    -- launch
    if t0 < THOR_LAUNCH then
        if fx_state.A.summon_on then
            -- from the kneel straight into the strike: up, apex, down, impact 1.2 s from here
            fx_state.A.base(ped, nil)
            fx_state.A.sky = fx_state.A.once(ped, "skystrike", false)
            fx_state.A.sky_seen = false
            fx_state.A.sky_tries = 0
            fx_state.A.summon_on = false
        end
        -- Stay frozen until contact. A physical free fall equips the parachute.
        call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", ped, 0.0, 0.0, 0.0)
        flash()
        strike(x, y, z)
        shake(true, 1.0)
        hud.hands_ok = false
    end
    if not thor_landed then
        local up = math.clamp((t-THOR_LAUNCH)/(THOR_BLACK-THOR_LAUNCH),0,1)
        local down = math.clamp((t-THOR_BLACK)/(THOR_DROP-THOR_BLACK),0,1)
        local height = 24 * (up*(2-up) - down*down)
        -- the strike clip keeps the hips in place: lowered by what it lifts the feet (kneel at the
        -- start, fist and knee on the ground at the impact)
        local sink = 0.0
        if fx_state.A.sky then
            -- only once the strike is really on the body (no sinking into the ground standing up)
            if not fx_state.A.sky_seen then
                local okp, p = pcall(vise.anim.is_playing, ped, fx_state.A.dict.skystrike, fx_state.A.clip.skystrike)
                fx_state.A.sky_seen = okp and p == true
                -- Allow the first request time to start before one phase-matched retry.
                if not fx_state.A.sky_seen and okp and fx_state.A.sky_tries == 0 and t - THOR_LAUNCH > 0.4 then
                    fx_state.A.sky_tries = (fx_state.A.sky_tries or 0) + 1
                    fx_state.A.once(ped, "skystrike", false, math.clamp((t - THOR_LAUNCH) / 1.97, 0.0, 0.9))
                end
            end
            if fx_state.A.sky_seen then
                sink = fx_state.A.sky_drop(t - THOR_LAUNCH)
            end
        end
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",ped,x,y,z+height-sink,true,true,true,0.0)
        if t >= THOR_BLACK then
            wear_kit(ped,dt)
            if kit.worn and t < THOR_DROP then
                call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",ped,true)
            end
        end
    end
    if t >= THOR_FADE_OUT and t < THOR_BLACK then
        hud.fade = (t - THOR_FADE_OUT) / (THOR_BLACK - THOR_FADE_OUT)
    elseif t >= THOR_BLACK and t < THOR_FADE_IN then
        hud.fade = 1.0
        if t0 < THOR_BLACK then
            -- the landing shot: wide and low on the ground, you drop out of the sky into it
            thor_cam_at(x + dx * 9.0 + dy * 3.0, y + dy * 9.0 - dx * 3.0, z + 0.3, ped, 62.0)
        end
    elseif t >= THOR_FADE_IN then
        hud.fade = math.max(0.0, 1.0 - (t - THOR_FADE_IN) / 0.2)
        if not thor_landed then
            if t >= THOR_DROP then
                thor_landed = true
                call("ENTITY::SET_ENTITY_VELOCITY","h,v3->",ped,0.0,0.0,0.0)
                end_summon(ped)
                if not kit.worn then release_kit(ped) end
                bind_motion(ped)
                motion.recovery=0.36
                thunder_slam(ped, 1.0, "landing")
                thor_on = true
                was_airborne = false
                was_flying = false
                air_peak = 0
                ult_cd = 0
                title_text = "GOD OF THUNDER"
                title_left = 3.5
                hint_left = if fx_state.Menu.open then 0 else 6
                objective_line("GOD OF THUNDER", 4)
                fx_state.V.say("arrive", 0, 2.2)
                give_hammer(ped)
                -- the strike clip carries its own impact and rise; without it, the superhero landing
                fx_state.A.kneel = false
                if fx_state.A.sky and not fx_state.A.sky_seen then
                    pcall(vise.anim.stop, ped, fx_state.A.dict.skystrike, fx_state.A.clip.skystrike, 0.0)
                    fx_state.A.sky = false
                    fx_state.A.say("the strike clip never showed on the body: superhero landing instead")
                end
                fx_state.A.land_start(ped, x, y, z, if fx_state.A.sky then "skystrike" else "land")
                fx_state.A.sky_seen = false
                if thor_cam >= 0 then
                    call("CAMERA::SHAKE_CAM", "i32,i32,f32->", thor_cam, SHAKE_SMALL, 0.18)
                    thor_cam_left = 1.3 -- hold the shot on the impact, then ease back to you
                end
            end
        end
    end
    if thor_landed and t >= THOR_FADE_IN + 0.25 then
        thor_t = -1
        hud.fade = 0
        return false
    end
    return true
end

-- ---------------------------------------------------------------- tick

-- ---------------------------------------------------------------- the menu
fx_state.Menu = { open = false, tab = 1, row = 1, wait = nil, toast = "", toast_t = 0.0, a = 0.0 }
fx_state.Menu.tabs = { "MOVES", "KEYS", "SETTINGS" }
fx_state.Menu.actions = {
    { "summon", "Summon / let go (hold)" }, { "storm", "Storm of Asgard" }, { "strike", "Hammer combo" }, { "throw", "Throw / whirl / beam" },
    { "aim", "Aim the lightning" }, { "fly", "Fly" }, { "boost", "Boost" }, { "menu", "This menu" },
}
fx_state.Menu.settings = {
    { "lock", "Lock-on", "Everything you throw goes to whoever you look at" },
    { "power", "Power", "How hard it all hits", { 0.5, 0.75, 1.0, 1.5, 2.0, 3.0 }, "%.2gx" },
    { "speed", "Flying speed", "", { 0.6, 0.8, 1.0, 1.3, 1.6, 2.0 }, "%.1fx" },
    { "endless", "Endless flight", "The lightning never lets go of you" },
    { "colour", "Lightning color", "Eyes, hands, beam and arcs" },
    { "voice", "Voice lines", "" },
    { "voice_vol", "Voice volume", "", { 0.25, 0.5, 0.75, 1.0 }, "%d%%" },
    { "vol", "Hammer volume", "", { 0.0, 0.25, 0.5, 0.75, 1.0 }, "%d%%" },
    { "music", "Summoning music", "" },
}
fx_state.Menu.moves = function(): any
    local n = fx_state.K.name
    return {
        { "Hold " .. n("summon"), "Summon Thor, or go back to normal" },
        { n("storm"), "Storm of Asgard: everyone goes up, then the sky falls" },
        { n("strike"), "Hammer combo. The third hit leaps into the ground" },
        { n("throw"), "Throw the hammer. It comes back" },
        { "Hold " .. n("throw"), "Charge Mjolnir; it chains through nearby enemies until none remain" },
        { "Hold " .. n("aim"), "Call the lightning down where you look" },
        { n("aim") .. " + " .. n("throw"), "Hold both: the lightning beam" },
        { if fx_state.C.keys.fly == 0x20 then "Jump, hold Space" else "Hold " .. n("fly"), "Fly. Let go to hover" },
        { n("boost") .. " + " .. n("fly"), "Boost" },
        { n("throw") .. " in the air", "Dive onto your target" },
        { "Tap " .. n("fly") .. " in the air", "Slam straight down" },
        { "R3 / D-pad Up", "Divine Burst: electrical shockwave around Thor" },
        { "B", "Chaos of Asgard: nearby NPCs turn on each other (80 m)" },
        { "Y", "Capture Bolt: lightning handcuffs nearby NPCs and levitates them 2 m above the ground (100 m)" },
        { "Throw at the sky", "Hurl the hammer upward: a blast destroys everything around Thor (meter-scaled)" },
        { "Left arrow / D-pad Left", "Lightning teleport to the active GPS waypoint" },
        { "Down arrow / D-pad Down", "Lightning Vortex: gathers enemies and cars, then blows them away" },
        { "PAGE UP / Home", "Show / hide the Thor keys panel" },
        { n("menu"), "Menu: moves, keys, settings" },
    }
end
fx_state.Menu.save = function()
    vise.storage.set("thor_menu", fx_state.C)
end
-- lecture manette du menu : le "deaf" normal est actif tant que le menu est ouvert,
-- donc on lit la manette directement ici (LB/RB = onglets, B = fermer).
fx_state.Menu.pad = function(name: string): boolean
    local ok, hit = pcall(vise.input.pad_just_pressed, name)
    return ok and hit == true
end
fx_state.Menu.say = function(line: string)
    fx_state.Menu.toast, fx_state.Menu.toast_t = line, 3.0
end
fx_state.Menu.close = function()
    local M = fx_state.Menu
    if M.open then
        M.open, M.wait = false, nil
        fx_state.K.deaf = 0.2 -- the key that closed it is not also a move
        M.save()
    end
end
fx_state.Menu.rows = function(): number
    local M = fx_state.Menu
    return if M.tab == 2 then #M.actions + 1 elseif M.tab == 3 then #M.settings + 1 else 0
end
fx_state.Menu.value = function(s: any): string
    local v = fx_state.C[s[1]]
    if s[1] == "colour" then
        return fx_state.tint()[1]
    elseif type(v) == "boolean" then
        return if v then "ON" else "OFF"
    end
    return string.format(s[5], if s[5] == "%d%%" then math.floor(v * 100 + 0.5) else v)
end
fx_state.Menu.change = function(step: number)
    local M, C = fx_state.Menu, fx_state.C
    local s = M.settings[M.row]
    if s == nil then
        return
    end
    if s[1] == "colour" then
        C.colour = (C.colour - 1 + step) % #fx_state.COLOURS + 1
    elseif type(C[s[1]]) == "boolean" then
        C[s[1]] = not C[s[1]]
    else
        local at = 1
        for i, v in s[4] do
            if math.abs(v - C[s[1]]) < math.abs(s[4][at] - C[s[1]]) then
                at = i
            end
        end
        C[s[1]] = s[4][math.clamp(at + step, 1, #s[4])]
    end
    if s[1] == "voice" and C.voice then
        fx_state.V.busy = -10.0
        fx_state.V.say("finish", 0)
    end
    M.save()
end
-- waiting for a new key: the first one pressed is it
fx_state.Menu.listen = function()
    local M, C, K = fx_state.Menu, fx_state.C, fx_state.K
    local action = M.actions[M.wait][1]
    for vk = 1, 0xDE do
        if K.raw(vk, "just_pressed") then
            if vk == 0x1B then
                M.wait = nil
                return
            elseif vk == 0x0D or vk == 0x24 or vk == 0x2D or vk == 0x5B or vk == 0x5C or (vk >= 0x25 and vk <= 0x28)
                or (vk >= 0x30 and vk <= 0x39) or vk == 0x57 or vk == 0x41 or vk == 0x53 or vk == 0x44 then
                M.say("That key is taken by the game or the menus. Pick another one")
                return
            elseif vk < 0xA0 or vk > 0xA5 then -- (left / right shift, ctrl and alt come in as plain ones too)
                for other, have in C.keys do
                    if have == vk and other ~= action then
                        C.keys[other] = C.keys[action] -- already in use: the two swap places
                        if other ~= "storm" and C.keys[other] == 0 then
                            C.keys[other] = fx_state.C0.keys[other]
                            if C.keys[other] == vk then
                                M.say("That one is needed for something else. Pick another one")
                                return
                            end
                        end
                    end
                end
                C.keys[action] = vk
                M.wait = nil
                M.say(M.actions[M.row][2] .. " is now " .. K.name(action))
                M.save()
                return
            end
        end
    end
end
fx_state.Menu.block = (function(): { number }
    local list = {}
    for w in string.gmatch("PHONE PHONE_UP PHONE_DOWN PHONE_LEFT PHONE_RIGHT PHONE_SELECT PHONE_CANCEL ATTACK ATTACK2 AIM MELEE_ATTACK MELEE_ATTACK_LIGHT MELEE_ATTACK_HEAVY MELEE_BLOCK RELOAD JUMP COVER CONTEXT CONTEXT_SECONDARY ENTER DIVE DUCK CROUCH SELECT_WEAPON CHARACTER_WHEEL", "%S+") do
        table.insert(list, joaat("INPUT_" .. w) % 0x100000000)
    end
    for _, h in { 0x4CF871D0, 0x07CE1E61, 0xF84FA74F, 0xB2F377E8, 0xE30CD707, 0xD9D0E1C0, 0xDE794E3E, 0xB73BCA77, 0xCEFD9220, 0x972F8D1E } do
        table.insert(list, h)
    end
    return list
end)()
fx_state.Menu.tick = function(dt: number)
    local M, C, K = fx_state.Menu, fx_state.C, fx_state.K
    M.toast_t = math.max(0.0, M.toast_t - dt)
    K.deaf = if M.open then 0.2 else math.max(0.0, K.deaf - dt)
    M.a = math.clamp(M.a + (if M.open then dt else -dt) * 8, 0, 1)
    if not mod_on then
        return
    end
    if M.open then
        for _, h in M.block do
            call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, h, false)
        end
        if M.wait ~= nil then
            M.listen()
            return
        end
    end
    if K.raw(C.keys.menu, "just_pressed") then
        if M.open then
            M.close()
        else
            M.open, M.wait, hint_left = true, nil, 0
            K.deaf = 0.2
        end
        return
    end
    if not M.open then
        return
    end
    if K.raw(0x08, "just_pressed") or pad_hit("B") or M.pad("B") then
        M.close()
        return
    end
    local n = M.rows()
    local tab = (if K.raw(0x45, "just_pressed") or K.raw(0x09, "just_pressed") then 1 else 0) - (if K.raw(0x51, "just_pressed") then 1 else 0)
    local side = (if K.raw(0x27, "just_pressed") then 1 else 0) - (if K.raw(0x25, "just_pressed") then 1 else 0)
    if M.tab < 3 and side ~= 0 then
        tab = side
    end
    if pad_hit("LB") or M.pad("LB") then
        tab = -1
    elseif pad_hit("RB") or M.pad("RB") then
        tab = 1
    end
    if tab ~= 0 then
        M.tab, M.row = (M.tab - 1 + tab) % #M.tabs + 1, 1
        return
    end
    if n == 0 then
        return
    end
    local move = (if K.raw(0x28, "just_pressed") then 1 else 0) - (if K.raw(0x26, "just_pressed") then 1 else 0)
    M.row = (M.row - 1 + move) % n + 1
    local enter = K.raw(0x0D, "just_pressed")
    if enter and M.row == n then
        if M.tab == 2 then
            C.keys = table.clone(fx_state.C0.keys)
            M.say("All keys are back to normal")
        else
            for k, v in fx_state.C0 do
                if k ~= "keys" then
                    C[k] = v
                end
            end
            M.say("All settings are back to normal")
        end
        M.save()
    elseif M.tab == 2 and enter then
        M.wait = M.row
    elseif M.tab == 2 and K.raw(0x2E, "just_pressed") and M.row < n and M.actions[M.row][1] == "storm" then
        C.keys.storm = 0
        M.save()
    elseif M.tab == 3 and (enter or side ~= 0) then
        M.change(if side ~= 0 then side else 1)
    end
end

vise.on_tick(function(dt: number)
    dt = math.clamp(if dt > 0 then dt else 1 / 60, 0.001, 0.1)
    clock += dt
    if thor_flash_t > 0 then
        thor_flash_t -= dt
    end
    hud.flash = math.max(0.0, thor_flash_t) / 0.35
    if hint_left > 0 then
        hint_left -= dt
    end
    if title_left > 0 then
        title_left -= dt
    end
    if ult_cd > 0 then
        ult_cd -= dt
    end
    if fx_state.divine_cd > 0 then fx_state.divine_cd = math.max(0.0, fx_state.divine_cd - dt) end
    if fx_state.teleport_cd > 0 then fx_state.teleport_cd = math.max(0.0, fx_state.teleport_cd - dt) end
    if fx_state.vortex_cd > 0 then fx_state.vortex_cd = math.max(0.0, fx_state.vortex_cd - dt) end
    if fx_state.chaos_cd > 0 then fx_state.chaos_cd = math.max(0.0, fx_state.chaos_cd - dt) end
    -- Surcharge divine : a 100 %, la jauge se verrouille 60 s et tout est x2.25.
    fx_state.pw_mult = if fx_state.super_t > 0 then 2.25 else 1.0 + fx_state.power_meter
    if fx_state.super_t > 0 then
        fx_state.power_meter = 1.0
        fx_state.super_t -= dt
        fx_state.super_zap(ped, dt)
        if fx_state.super_t <= 0 then
            fx_state.super_t = 0.0
            fx_state.power_meter = 0.0
            fx_state.pw_mult = 1.0
            fx_state.divine_cd = 0.0
            fx_state.teleport_cd = 0.0
            fx_state.vortex_cd = 0.0
            fx_state.chaos_cd = 0.0
            ult_cd = 0.0
            local sx, sy, sz = pos_of(ped)
            if sx ~= nil then
                shockwave(ped, sx :: number, sy :: number, sz :: number, 30.0, 110.0, 45.0)
                strike(sx :: number, sy :: number, sz :: number)
                flash()
                shake(true, 2.0)
            end
            objective_line("DECHARGE FINALE - capacites pretes !", 3.0)
            vise.log("thor: super charge ended - meter 0, all cooldowns reset")
        end
    elseif fx_state.power_meter >= 0.999 then
        fx_state.super_t = 60.0
        fx_state.super_zap_t = 0.0
        objective_line("SURCHARGE DIVINE ! 60 secondes a 225 % !", 3.0)
        vise.log("thor: SUPER CHARGE activated - 60 s of x2.25 + auto electrocution")
        flash()
        shake(true, 2.0)
    end
    fx_state.weather_tick(dt)
    hud.ult = if ult_cd > 0 then 1.0 - ult_cd / ULT_COOLDOWN else 1.0
    if slow_dirty and real_clock() >= slow_until then
        slowmo_end()
    end
    -- heartbeat so Compound V knows this mod owns END, even after it hot-reloads
    tell_t -= dt
    if tell_t <= 0 then
        tell_t = 1.0
        tell_state(true)
    else
        tell_state(false)
    end

    if not vise.native.available() then
        return
    end
    if not mod_on then
        fx_state.Menu.close()
    end
    fx_state.Menu.tick(dt)
    fx_state.V.tick()
    thor_cam_tick(dt)
    fx_state.A.scan(dt)
    if not mod_on then
        if thor_t >= 0 or thor_on or hud.fade > 0 or storm_on then
            thor_reset(player_ped()) -- switched off mid-thunder: never leave the screen black
        end
        return
    end

    local ped = player_ped()
    if ped == nil then
        return
    end

    if thor_on or thor_t >= THOR_LAUNCH - 0.45 then
        fx_state.eyeTick(ped)
    end
    if thor_on then
        fx_state.auraTick(ped)
    end
    if motion.owner and motion.owner~=ped then
        local previous=motion.owner
        if vise.native.handle_valid(previous) then
            fly_stop(previous)
            pose_off(previous)
        else
            fly_stop(nil)
            pose_off(nil)
        end
    end
    if motion.recovery>0 then
        motion.recovery=math.max(0,motion.recovery-dt)
        if motion.recovery==0 then
            clear_motion()
        else
            animate_motion(dt,0,0,0,math.sin(math.pi*(motion.recovery/0.36)^2))
        end
    end

    -- things that land a beat later
    for i = #jobs, 1, -1 do
        local j = jobs[i]
        j.t -= dt
        if j.t <= 0 then
            table.remove(jobs, i)
            pcall(j.f, ped)
        end
    end

    -- project the lightning arcs for the HUD
    table.clear(hud_arcs)
    for i = #arcs, 1, -1 do
        local a = arcs[i]
        a.left -= dt
        if a.left <= 0 then
            table.remove(arcs, i)
        else
            local pts: { { number } } = {}
            for _, p in a.pts do
                local sx, sy = to_screen(p[1], p[2], p[3])
                if sx == nil then
                    pts = {}
                    break
                end
                table.insert(pts, { sx :: number, sy :: number })
            end
            if #pts > 1 then
                table.insert(hud_arcs, { a = math.clamp(a.left / a.life * 1.6, 0.0, 1.0), pts = pts })
            end
        end
    end

    -- project the hammer lock-on boxes (targets within 80 m of the hammer)
    local lock_boxes = {}
    local cast = fx_state.A.cast
    if cast and cast.x and not cast.back then
        local cpx, cpy, cpz = pos_of(ped)
        if cpx then
            for _, h in fx_state.lockTargets or {} do
                if vise.native.handle_valid(h) then
                    local tx, ty, tz = pos_of(h)
                    if tx then
                        local sx, sy = to_screen(tx :: number, ty :: number, tz :: number)
                        if sx and sy then
                            local ddx, ddy, ddz = (tx :: number) - (cpx :: number), (ty :: number) - (cpy :: number), (tz :: number) - (cpz :: number)
                            local far = math.max(2, math.sqrt(ddx * ddx + ddy * ddy + ddz * ddz))
                            table.insert(lock_boxes, { sx :: number, sy :: number, math.clamp(2.2 / far, 0.03, 0.16) })
                        end
                    end
                end
            end
        end
    end
    hud.boxes = lock_boxes

    fx_state.A.fadeTick(ped)
    -- the landing clip holds you where you came down (kneel, fist on the ground, rise)
    local landing_now = fx_state.A.land_tick(ped, dt)

    -- the summoning owns you while it plays
    if thor_tick(ped, dt) then
        return
    end

    local ok_foot, on_foot_raw = call("PED::IS_PED_ON_FOOT", "h->b", ped)
    local on_foot = ok_foot and on_foot_raw == true
    local ok_air, in_air = call("ENTITY::IS_ENTITY_IN_AIR", "h->b", ped)
    local ok_fall, falling = call("PED::IS_PED_FALLING", "h->b", ped)
    local airborne = (ok_air and in_air == true) or (ok_fall and falling == true)

    -- La nage fait renvoyer false à IS_PED_ON_FOOT : on la traite comme un état
    -- autorisé pour conserver les pouvoirs et le vol de Thor dans l'eau.
    local ok_swim, swimming = call("PED::IS_PED_SWIMMING", "h->b", ped)
    local ok_underwater, underwater = call("PED::IS_PED_SWIMMING_UNDER_WATER", "h->b", ped)
    local swimming_in_water =
        (ok_swim and swimming == true)
        or (ok_underwater and underwater == true)

    -- END: hold = summon / let go, tap (while you're thunder) = Storm of Asgard
    local end_down = fx_state.K.down("summon")
    if end_down then
        hold_log_t -= dt
        if hold_log_t <= 0 then
            hold_log_t = 1.0
            vise.log(string.format("thor: END held %.1f s (thor %s)", math.max(thor_hold, 0), tostring(thor_on)))
        end
        if thor_hold >= 0 then
            thor_hold += dt
            -- the bar only shows once it's clearly a hold, so a tap doesn't flicker it
            hud.hold = if thor_hold > TAP_MAX or not thor_on then math.min(1.0, thor_hold / THOR_HOLD) else 0.0
            if thor_hold >= THOR_HOLD then
                thor_hold = -1 -- latched until you let go
                hud.hold = 0
                if thor_on and flying then
                    objective_line("Land first.", 2)
                elseif thor_on then
                    thor_reset(ped)
                    thor_hold = -1 -- still latched: holding on must not summon again
                    objective_line("The thunder fades.", 3)
                    fx_state.V.say("leave", 0, 0.5)
                    vise.log("thor: the thunder fades")
                    end_was_down = true
                    return
                elseif on_foot and not airborne then
                    local px, py, pz = pos_of(ped)
                    if px ~= nil then
                        thor_start = { px :: number, py :: number, pz :: number }
                        thor_t = 0.0
                        tell_state(false)
                        vise.log("thor: GOD OF THUNDER summoned")
                        end_was_down = true
                        return
                    end
                end
            end
        end
    else
        hold_log_t = 0.0
        if end_was_down and thor_on and thor_hold > 0 and thor_hold < TAP_MAX then
            if fx_state.C.keys.storm == 0 then
                fx_state.A.storm_ask = true
            end
        end
        thor_hold = 0
        hud.hold = 0
    end
    end_was_down = end_down
    if fx_state.C.keys.storm ~= 0 and fx_state.K.hit("storm") then
        fx_state.A.storm_ask = true
    end
    if fx_state.A.storm_ask then
        fx_state.A.storm_ask = false
        if thor_on and ult_cd <= 0 and on_foot then
            ult_start(ped)
        elseif thor_on and ult_cd > 0 then
            objective_line(string.format("The storm gathers... %d s", math.ceil(ult_cd)), 2)
        end
    end

    if not thor_on then
        hud.hands_ok = false
        hud.bolt_ok = false
        fx_state.vortex.active = false
        return
    end

    immortal(ped, true, dt) -- no damage, no ragdoll, can't be knocked down
    ult_tick(ped, dt)

    -- Contrôles : R3 = Rafale divine, B = Chaos, Y = désarmement, ← = GPS, ↓ = vortex.
    -- PAGE UP (ou Home) affiche / masque le panneau des touches. Le menu : PAGE DOWN.
    if not fx_state.Menu.open and fx_state.K.deaf <= 0 then
        if pad_hit("B") and fx_state.chaos_cd <= 0 then
            fx_state.chaos_start(ped)
        end
        if pad_hit("Y") then
            fx_state.disarm_bolt(ped)
        end
        if (pad_hit("RS") or pad_hit("DPAD_UP")) and fx_state.divine_cd <= 0 then
            fx_state.divine_cd = 2.4
            divine_burst(ped)
        end
        if (pad_hit("DPAD_LEFT") or fx_state.K.raw(0x25, "just_pressed")) and not fx_state.teleport.active then
            fly_stop(ped)
            if pose_frozen then
                pose_off(ped)
            end
            teleport_start(ped)
        end
        if (fx_state.K.raw(0x28, "just_pressed") or pad_hit("DPAD_DOWN"))
            and fx_state.vortex_cd <= 0 and not fx_state.teleport.active and not fx_state.vortex.active then
            fx_state.vortex_start(ped)
        end
        if fx_state.K.raw(0x24, "just_pressed") or fx_state.K.raw(0x21, "just_pressed") then
            fx_state.keys_panel = not fx_state.keys_panel
        end
    end
    if fx_state.teleport.active then
        teleport_tick(ped, dt)
        if fx_state.teleport.active then
            hud.force = fx_state.power_meter
            return
        end
    end
    fx_state.vortex_tick(ped, dt)
    force_field_tick(ped, dt)

    if not on_foot and not swimming_in_water then
        fx_state.A.catchProp(false)
        fx_state.A.whirlTick(ped, dt, false)
        fly_stop(ped)
        if pose_frozen then
            pose_off(ped)
        end
        was_flying = false
        was_airborne = false
        charge = 0
        hud.hands_ok = false
        hud.bolt_ok = false
        hud.diving = false
        hud.speed = 0
        return
    end

    if landing_now then
        fx_state.A.catchProp(false)
        fx_state.A.whirlTick(ped, dt, false)
        hud.hands_ok = false
        hud.bolt_ok = false
        return
    end

    if not move_rate_on then
        move_rate_on = true
    end
    call("PED::SET_PED_MOVE_RATE_OVERRIDE", "h,f32->", ped, MOVE_RATE)

    local space = FLIGHT and (fx_state.K.down("fly") or pad_down("X"))
    local sprint = fx_state.K.down("boost") or pad_down("A")
    local rmb = fx_state.K.down("aim") or trigger_down("LT")
    local fire = fx_state.K.hit("throw")
    for _, b in PAD_FIRE do
        local okp, hit = pcall(vise.input.pad_just_pressed, b)
        if okp and hit == true and fx_state.K.deaf <= 0 then
            fire = true
        end
    end
    -- Use raw mouse / trigger input for charge while native attack is suppressed.
    local lmb = fx_state.K.down("throw") or trigger_down("RT")
    local releasedThrow = not lmb and lmb_hold > 0
    if lmb then
        lmb_hold += dt
    elseif lmb_hold > 0 then
        last_hold, last_hold_at = lmb_hold, clock
        lmb_hold = 0
    end
    -- the game's melee button (R / Backspace, pad B)
    local melee_press = fx_state.K.hit("strike")
        or (fx_state.C.keys.strike == 0x52 and fx_state.K.deaf <= 0 and fx_state.K.raw(0x08, "just_pressed")) -- the game's other melee key
    do
        local okp, hit = pcall(vise.input.pad_just_pressed, "B")
        if okp and hit == true and fx_state.K.deaf <= 0 then
            melee_press = true
        end
    end
    do
        -- a press during a swing is kept, so the combo flows
        local A = fx_state.A
        if melee_press then
            A.buffered = clock
        elseif clock - (A.buffered or -9) < 0.45 and swing_t < 0 and punch_cd <= 0 and not flying then
            melee_press = true
        end
        if melee_press and swing_t < 0 and punch_cd <= 0 then
            A.buffered = -9
        end
    end
    -- thunder needs fists or the hammer in hand (guns get put away again by hammer_check)
    return_tick(ped, dt)
    hammer_check(ped, dt)
    if recall_fx then
        -- the hammer tears back through the air into your hand
        recall_fx = false
        local px, py, pz = pos_of(ped)
        if px ~= nil then
            local rx, ry, rz = hand(ped, HAND_R, px :: number, py :: number, pz :: number)
            local from = recall_from
            if from ~= nil then
                add_arc({ from, { rx, ry, rz } }, 0.12)
            else
                local a = math.random() * TWO_PI
                add_arc({ { rx + math.cos(a) * 14, ry + math.sin(a) * 14, rz + 5 }, { rx + math.cos(a) * 6, ry + math.sin(a) * 6, rz + 2 }, { rx, ry, rz } }, 0.4)
            end
            light(rx, ry, rz, 140, 190, 255, 6.0, 90.0)
        end
        recall_from = nil
        flash()
        shake(false, 0.35)
    end
    learn_hammer_model(ped, dt)
    if real_begin then
        real_begin = false
        local held = if lmb then lmb_hold elseif clock - last_hold_at < 0.8 then last_hold else 0.0
        local power = math.clamp((held - THROW_HOLD_MIN) / (THROW_HOLD_FULL - THROW_HOLD_MIN), 0.0, 1.0)
        real = { ent = hand_ent, t = 0.0, has = false, lx = 0.0, ly = 0.0, lz = 0.0, flew = false, prev = 0.0, peak = 0.0, find_t = 0.0, power = power, seen = {}, target = nil, hits = 0, homing_age = 0.0, target_contact = false }
        vise.log(string.format("thor: click was held %.2f s -> throw power %.2f", held, power))
        real_active = true
        vise.log("thor: the hammer left your hand, following it")
        fx_state.S.out, fx_state.S.recalled = true, false
        fx_state.S.play("throw")
    end
    real_tick(ped, dt)
    fx_state.A.castTick(ped, dt)
    local unarmed = can_thor
    if hammer_broken then
        local ok_a, armed = call("WEAPON::IS_PED_ARMED", "h,i32->b", ped, 6)
        unarmed = not (ok_a and armed == true)
    end
    local aiming = rmb and unarmed and not fx_state.A.cast
    local beam_on = false
    do
        local A = fx_state.A
        if A.beam == nil then A.beam = 1.0 end
        -- aim + hold the click: the beam, for as long as it lasts (a click by itself is still one bolt)
        beam_on = aiming and not diving and lmb and lmb_hold > 0.25 and not A.beam_dry and hammer_name ~= nil
            and not (A.cur == "salute" and clock - A.salute_at < 0.6)
        if beam_on then
            A.beam -= dt / 3.2
            if A.beam <= 0 then A.beam, A.beam_dry = 0.0, true end
        else
            A.beam = math.min(1.0, A.beam + dt / 5)
            if not lmb and A.beam > 0.2 then A.beam_dry = false end
        end
        hud.beam = if beam_on or A.beam < 0.999 then A.beam else nil
    end
    hud.hammer = hammer_name ~= nil
    fx_state.T.tick(ped, dt, aiming or flying or lmb_hold > 0.1 or fx_state.A.cast ~= nil, if flying then 0.24 elseif aiming then 0.16 else 0.2)

    -- how high you are (for the dive and for fall slams)
    local height = 0.0
    if airborne and not height_broken then
        local ok_h, h = call("ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND", "h,b->f32", ped, false)
        if ok_h and type(h) == "number" and h == h and h > -5 and h < 5000 then
            height = h
            if not height_logged then
                height_logged = true
                vise.log(string.format("thor: height above ground reads %.1f m", h))
            end
        elseif not ok_h then
            height_broken = true
            vise.log("thor: height above ground isn't readable (" .. tostring(h) .. "), dive works from flight only")
        end
    end
    if airborne then
        air_peak = math.max(air_peak, height)
    end

    -- the sky never quite settles around you
    thor_ambient_t -= dt
    if thor_ambient_t <= 0 and fx_state.super_t > 0 then
        thor_ambient_t = 4 + math.random() * 4
        local px, py, pz = pos_of(ped)
        if px ~= nil then
            local a = math.random() * TWO_PI
            local r = 16 + math.random() * 16
            strike((px :: number) + math.cos(a) * r, (py :: number) + math.sin(a) * r, pz :: number)
        end
    end

    -- FLIGHT: jump + hold SPACE. Click / melee in the air = come down like a meteor.
    if flying then
        fly_tick(ped, dt, space, sprint, (fire and not aiming) or melee_press)
        fire = false
        melee_press = false
    elseif FLIGHT and (airborne or swimming_in_water or fx_state.C.keys.fly ~= 0x20) and space and fly_energy >= FLY_MIN_START then
        fly_start(ped)
        if flying then pose_on(ped, dt) end
    end
    if not flying and not airborne then
        fly_energy = math.min(1.0, fly_energy + dt / FLY_REFILL)
    end
    hud.energy = fly_energy
    hud.flying = flying
    -- the throw's power while you hold the click (hammer in hand, on the ground)
    hud.smash = if lmb and hammer_name ~= nil and not flying and not aiming then math.clamp((lmb_hold - THROW_HOLD_MIN) / (THROW_HOLD_FULL - THROW_HOLD_MIN), 0.0, 1.0) else 0.0

    -- a real fall (not flight) from high up still lands as a slam (jamais pendant un vol de foudre)
    if was_airborne and not airborne and not flying and not fx_state.teleport.active and air_peak >= FALL_SLAM_HEIGHT then
        thunder_slam(ped, math.clamp(0.5 + air_peak / 50.0, 0.6, 1.4), "fall from " .. math.floor(air_peak) .. " m")
    end
    if not airborne then
        air_peak = 0
    end
    was_flying = flying
    was_airborne = airborne and not flying

    hands_hud(ped, if aiming then 0.55 + 0.45 * charge else 0.55)

    -- AIM: hold it and the lightning comes down where you look. BOOM when the ring is full, or
    -- when you let go (a click throws it right now).
    hud.bolt_ok = false
    if bolt_cd > 0 then
        bolt_cd -= dt
    end
    local function boom(why: string)
        local pt = aim_pt
        if pt == nil then
            return
        end
        bolt_cd = BOLT_EVERY
        local px, py, pz = pos_of(ped)
        local from: { number }? = nil
        if px ~= nil then
            local rx, ry, rz = hand(ped, HAND_R, px :: number, py :: number, pz :: number)
            from = { rx, ry, rz }
        end
        local n = chain_bolt(ped, pt[1], pt[2], pt[3], charge, from)
        vise.log(string.format("thor: BOLT charge %.2f chained to %d (%s)", charge, n, why))
        if charge >= 0.95 then
            thor_flash_t = 0.14
        end
        charge = 0
        full_t = 0
        aim_fired = true
    end
    if aiming and not diving then
        if not was_aiming then
            aim_fired = false
        end
        -- on the ground the hammer is lifted first: the charge starts once it is at full reach
        -- (0.67 s into the lift), not while the arm is still on its way up
        if not (not flying and not airborne and fx_state.A.cur == "salute" and clock - fx_state.A.salute_at < 0.67) then
            charge = math.min(1.0, charge + dt / CHARGE_SECONDS)
        end
        local ok_c, cx, cy, cz = call("CAMERA::GET_GAMEPLAY_CAM_COORD", "->v3")
        local px, py, pz = pos_of(ped)
        if ok_c and px ~= nil then
            local fx, fy, fz, yaw = cam_forward()
            if not flying and not airborne then
                -- the hammer goes up to the sky while it charges; you turn with the camera
                pose_on(ped, dt)
                call("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, heading_rad(yaw))
            end
            local hx, hy, hz = probe(ped, cx + fx * 4, cy + fy * 4, cz + fz * 4, cx + fx * AIM_RANGE, cy + fy * AIM_RANGE, cz + fz * AIM_RANGE)
            if fx_state.T.h ~= nil then
                hx, hy, hz = fx_state.T.x, fx_state.T.y, fx_state.T.z
            end
            aim_pt = { hx, hy, hz }
            local rx, ry, rz = hand(ped, HAND_R, px :: number, py :: number, pz :: number)
            do
                -- the hammer reaches full extension: the sky answers into it, once per raise
                local A = fx_state.A
                if not A.struck and not flying and not airborne and (A.cur == "salute" or A.cur == "salutehold") and clock - A.salute_at >= 0.67 then
                    A.struck = true
                    strike(rx, ry, rz)
                    add_arc({ { rx + 0.8, ry - 0.5, rz + 24.0 }, { rx - 0.4, ry + 0.3, rz + 10.0 }, { rx, ry, rz + 0.35 } }, 0.28)
                    light(rx, ry, rz + 0.3, 150, 200, 255, 7.0, 140.0)
                    thor_flash_t = 0.1
                end
            end
            full_t = if charge >= 1.0 then full_t + dt else 0.0
            if beam_on then
                fx_state.A.beamTick(ped, dt, rx, ry, rz, hx, hy, hz)
                charge, full_t = 1.0, 0.0
                aim_fired = true
            elseif fx_state.A.beam_was then
                fx_state.A.beam_was = false
                charge, bolt_cd = 0.0, 0.25
            end
            if bolt_cd <= 0 and not beam_on then
                if full_t >= AUTO_BOLT_AFTER then
                    boom("full")
                elseif releasedThrow and last_hold <= 0.25 then
                    boom("click")
                end
            end
            fire = false
            light(hx, hy, hz + 1.0, 120, 170, 255, 6.0 + 6.0 * charge, 40.0 + 60.0 * charge)
            local s1x, s1y = to_screen(rx, ry, rz)
            local s2x, s2y = to_screen(hx, hy, hz)
            if s1x and s2x then
                hud.bx, hud.by, hud.tx, hud.ty = s1x, s1y :: number, s2x, s2y :: number
                hud.bolt_ok = true
            end
        end
    else
        -- let go early: what was charged still comes down
        if was_aiming and not aim_fired and charge >= RELEASE_MIN and bolt_cd <= 0 and unarmed then
            boom("let go")
        end
        charge = math.max(0.0, charge - dt * 2.0)
        full_t = 0
        if pose_frozen and not flying then
            pose_off(ped) -- arms down, you can move again
        end
    end
    was_aiming = aiming and not diving
    hud.charge = charge

    -- pending fling from the last hit: everyone in front of where you look goes flying
    if fling_left > 0 then
        fling_left -= dt
        if fling_left <= 0 then
            fling_left = -1
            local px, py, pz = pos_of(ped)
            if px ~= nil then
                local fx, fy = fling_dir[1], fling_dir[2]
                local k = fling_k
                local reach = REACH * (0.7 + 0.2 * k)
                local near = targets_near(ped, px :: number, py :: number, pz :: number, reach + 3.0)
                local launched = 0
                for _, t in near do
                    local dx, dy = t.x - (px :: number), t.y - (py :: number)
                    local d = math.sqrt(dx * dx + dy * dy)
                    -- right on top of you, or within reach in the half in front of you
                    if d < 1.6 or (d < reach and (dx * fx + dy * fy) / d > 0.1) then
                        push(t.h, fx * PUSH * k, fy * PUSH * k, LIFT * k)
                        launched += 1
                    end
                end
                vise.log(string.format("thor: hit launched %d of %d near (reach %.1f m)", launched, #near, reach))
            end
        end
    end

    -- HAMMER HIT (the game's own melee): the swing is watched through the hammer hand. Lightning
    -- strikes at the moment it lands, and only if it lands on someone / something.
    local function look_flat(): (number, number)
        local cfx, cfy = cam_forward()
        local l = math.sqrt(cfx * cfx + cfy * cfy)
        if l < 0.05 then
            return fling_dir[1], fling_dir[2]
        end
        return cfx / l, cfy / l
    end
    if punch_cd > 0 then
        punch_cd -= dt
    end
    if combo_left > 0 then
        combo_left -= dt
        if combo_left <= 0 then
            combo = 0
        end
    end
    local grounded = not aiming and not airborne and unarmed and not end_down and not flying
    if melee_press and not fx_state.A.cast and grounded and punch_cd <= 0 and swing_t < 0 then
        swing_t = 0.0
        swing_armed = false
        swing_rel = nil
        local A = fx_state.A
        A.strike, A.toward = nil, nil
        if A.attacks and hammer_name ~= nil then
            local n = if clock - A.step_at < 1.25 then A.step % 3 + 1 else 1
            if A.have["strike" .. n] and A.once(ped, "strike" .. n, n < 3) then
                A.strike, A.step, A.step_at = n, n, clock
                -- he goes for the closest one in front of you: turns to them and closes the gap
                local px, py, pz = pos_of(ped)
                if px ~= nil then
                    local lx, ly = look_flat()
                    for _, t in targets_near(ped, px, py :: number, pz :: number, 7) do
                        local dx, dy = t.x - px, t.y - (py :: number)
                        local d = math.sqrt(dx * dx + dy * dy)
                        if fx_state.C.lock and not t.veh and d > 0.3 and (dx * lx + dy * ly) / d > 0.35 and math.abs(t.z - (pz :: number)) < 2 and not fx_state.T.dead(t) then
                            A.toward = { dx / d, dy / d, math.clamp((d - 1.3) / A.contact[n], 0, 15) }
                            call("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, heading_rad(math.atan2(-dx, dy)))
                            break
                        end
                    end
                end
            else
                A.once(ped, "swing", true) -- Astra's swing over the game's own hit
            end
        end
    end
    do
        local A = fx_state.A
        local ready = (A.have.throw3 or A.have.throw) and A.attacks and clock - A.grip_at < 0.6
        local eligible = ready and grounded and hammer_name ~= nil and not real_active and not melee_press
        if A.cast or eligible then
            call("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",0,0x07CE1E61,false)
        end
        if not eligible or A.cast then
            A.charging = false
        elseif lmb then
            if lmb_hold <= dt or fire then A.charging = true end
        elseif (releasedThrow and A.charging) or fire then
            A.charging = false
            local held = if releasedThrow then last_hold else 0
            local new = A.have.throw3 and A.once(ped,"throw3",false)
            if new or A.once(ped,"throw",false) then
                A.cast = {start=clock,wait=if new then 0.30 else 0.5,power=math.clamp((held-THROW_HOLD_MIN)/(THROW_HOLD_FULL-THROW_HOLD_MIN),0,1)}
            end
        end
    end
    fx_state.A.whirlTick(ped, dt, hammer_name ~= nil and ((fx_state.A.charging and lmb and lmb_hold > 0.16) or (flying and clock < (fx_state.A.whirl_until or 0))))
    if swing_t >= 0 then
        swing_t += dt
        local px, py, pz = pos_of(ped)
        if px == nil or not grounded then
            swing_t = -1
        else
            local PX, PY, PZ = px :: number, py :: number, pz :: number
            local hx0, hy0, hz0 = hand(ped, HAND_R, PX, PY, PZ)
            local rel = { hx0 - PX, hy0 - PY, hz0 - PZ }
            local v = 0.0
            local last = swing_rel
            if last ~= nil then
                v = math.sqrt((rel[1] - last[1]) ^ 2 + (rel[2] - last[2]) ^ 2 + (rel[3] - last[3]) ^ 2) / dt
            end
            swing_rel = rel
            if v > SWING_FAST then
                swing_armed = true
            end
            local A = fx_state.A
            local go = A.toward
            if go ~= nil and go[3] > 0.5 and swing_t < A.contact[A.strike or 1] then
                call("ENTITY::SET_ENTITY_VELOCITY", "h,v3->", ped, go[1] * go[3], go[2] * go[3], 0.0)
            end
            local seen = swing_armed and v < SWING_STOP and swing_t > 0.12
            if A.strike ~= nil then
                seen = swing_t >= A.contact[A.strike] -- his own clip: the moment it lands is known
            end
            if seen or swing_t >= SWING_MAX then
                local took = swing_t
                swing_t = -1
                punch_cd = if A.strike == 3 then 0.5 else 0.12
                local fx, fy = look_flat()
                if go ~= nil then
                    fx, fy = go[1], go[2]
                end
                local k = power_k()
                -- what did it land on? someone / a car in front of you, a wall or prop the hammer
                -- reaches, or the ground when the hammer comes all the way down
                local cx: number?, cy: number?, cz: number? = nil, nil, nil
                local what = ""
                for _, t in targets_near(ped, PX, PY, PZ, CONTACT_REACH + 1.5) do
                    local dx, dy = t.x - PX, t.y - PY
                    local d = math.sqrt(dx * dx + dy * dy)
                    local reach = if t.veh then CONTACT_REACH + 1.5 else CONTACT_REACH
                    if d < 1.2 or (d < reach and (dx * fx + dy * fy) / d > 0.3) then
                        local near = math.min(d, 1.8) / math.max(d, 0.01)
                        cx, cy, cz = PX + dx * near, PY + dy * near, t.z + 0.2
                        what = if t.veh then "a car" else "someone"
                        break
                    end
                end
                if cx == nil then
                    local sx, sy, sz = PX + fx * 0.4, PY + fy * 0.4, PZ + 0.25
                    local wx, wy, wz, hit = probe(ped, sx, sy, sz, sx + fx * 2.3, sy + fy * 2.3, sz)
                    if hit then
                        cx, cy, cz, what = wx, wy, wz, "a wall / prop"
                    end
                end
                if cx == nil and A.strike == 3 then
                    cx, cy, cz, what = PX + fx * 1.2, PY + fy * 1.2, PZ - 0.95, "the ground (the big one)"
                end
                if cx == nil and rel[3] < -0.45 and A.strike == nil then
                    cx, cy, cz, what = hx0 + fx * 0.5, hy0 + fy * 0.5, PZ - 0.95, "the ground"
                end
                if cx ~= nil then
                    combo += 1
                    combo_left = COMBO_WINDOW
                    local tx, ty, tz = cx :: number, cy :: number, cz :: number
                    -- a small one: one bolt and a shove, right where the hammer landed
                    strike(tx, ty, tz)
                    explode(tx, ty, tz, EXP_GRENADE, 0.75 * k, true, 0.3)
                    shake(false, 0.3 * k)
                    fling_dir = { fx, fy }
                    fling_k = k
                    fling_left = 0.04
                    vise.log(string.format("thor: HIT %d landed on %s after %.2f s (%s)", combo, what, took, if seen then "hand stopped" else "timed"))
                    if A.strike == 3 or (A.strike == nil and combo >= 3) then
                        if A.strike == 3 then
                            flash()
                            shake(true, 1.0)
                            slowmo(0.4, 0.22)
                            thor_flash_t = 0.12
                            fx_state.V.say("finish", 40, 0.35)
                        end
                        combo = 0
                        combo_left = 0
                        thunderclap(ped, tx, ty, PZ)
                    end
                else
                    vise.log(string.format("thor: swing landed on nothing after %.2f s (%s)", took, if seen then "hand stopped" else "timed"))
                end
            end
        end
    end
end)

-- ---------------------------------------------------------------- mod list (0 / HOME)

local function hello()
    vise.events.emit("modswitch:hello", {
        id = ID,
        name = "Thor",
        keys = "hold END = god of thunder, tap END = Storm of Asgard",
    })
end
vise.events.on("modswitch:ping", hello)
vise.events.on("modswitch:set", function(p)
    if type(p) == "table" and p.id == ID and type(p.on) == "boolean" then
        mod_on = p.on
    end
end)
hello()

vise.on_unload(function()
    thor_reset(player_ped())
end)

-- ---------------------------------------------------------------- draw

vise.ui.on_hud(function()
    if not mod_on then
        return
    end
    if not fx_state._hud_log then
        fx_state._hud_log = true
        vise.log("thor: HUD is drawing (bars + keys panel)")
    end
    local vw, vh = vise.ui.viewport_size()
    local u = math.clamp(vh / 1080, 0.65, 2.5)
    local tint = fx_state.tint()

    local function bolt(x1: number, y1: number, x2: number, y2: number, w: number, a: number)
        local dx, dy = x2 - x1, y2 - y1
        local len = math.max(1.0, math.sqrt(dx * dx + dy * dy))
        local nx, ny = -dy / len, dx / len
        local segs = math.clamp(math.floor(len / 28), 3, 14)
        local px, py = x1, y1
        for i = 1, segs do
            local t = i / segs
            local j = if i == segs then 0.0 else (math.random() - 0.5) * len * 0.16
            local qx, qy = x1 + dx * t + nx * j, y1 + dy * t + ny * j
            vise.ui.draw_line(px, py, qx, qy, tint[2], tint[3], tint[4], 0.3 * a, w * 3.5)
            vise.ui.draw_line(px, py, qx, qy, 0.75 + 0.25 * tint[2], 0.75 + 0.25 * tint[3], 0.75 + 0.25 * tint[4], a, w)
            -- a little fork now and then
            if i < segs and math.random() < 0.22 then
                local fl = len * (0.05 + math.random() * 0.08)
                local fa = math.random() * TWO_PI
                vise.ui.draw_line(qx, qy, qx + math.cos(fa) * fl, qy + math.sin(fa) * fl, 0.5 + 0.5 * tint[2], 0.5 + 0.5 * tint[3], 0.5 + 0.5 * tint[4], 0.7 * a, w * 0.6)
            end
            px, py = qx, qy
        end
    end

    local function ring(cx: number, cy: number, r: number, frac: number, cr: number, cg: number, cb: number, a: number, w: number)
        local n = 28
        local last = math.floor(n * math.clamp(frac, 0.0, 1.0))
        for i = 0, last - 1 do
            local a1 = -math.pi / 2 + (i / n) * TWO_PI
            local a2 = -math.pi / 2 + ((i + 1) / n) * TWO_PI
            vise.ui.draw_line(cx + math.cos(a1) * r, cy + math.sin(a1) * r, cx + math.cos(a2) * r, cy + math.sin(a2) * r, cr, cg, cb, a, w)
        end
    end

    -- chain lightning / slam arcs (real world points, projected in the tick)
    for _, arc in hud_arcs do
        for i = 1, #arc.pts - 1 do
            local p, q = arc.pts[i], arc.pts[i + 1]
            bolt(p[1] * vw, p[2] * vh, q[1] * vw, q[2] * vh, 2.6 * u, arc.a)
            bolt(p[1] * vw, p[2] * vh, q[1] * vw, q[2] * vh, 1.2 * u, 0.7 * arc.a)
        end
        local e = arc.pts[#arc.pts]
        vise.ui.draw_rect(e[1] * vw - 16 * u, e[2] * vh - 16 * u, 32 * u, 32 * u, 0.4 + 0.6 * tint[2], 0.4 + 0.6 * tint[3], 0.4 + 0.6 * tint[4], 0.4 * arc.a, 16 * u)
    end

    -- Hammer lock-on boxes (Iron Man style corner brackets)
    for _, b in hud.boxes or {} do
        local s = b[3] * vh
        local x, y = b[1] * vw, b[2] * vh
        local half, arm = s * 0.62, s * 0.26
        vise.ui.draw_line(x - half, y - half, x - half + arm, y - half, tint[2], tint[3], tint[4], 0.95, 2.5 * u)
        vise.ui.draw_line(x - half, y - half, x - half, y - half + arm, tint[2], tint[3], tint[4], 0.95, 2.5 * u)
        vise.ui.draw_line(x + half, y - half, x + half - arm, y - half, tint[2], tint[3], tint[4], 0.95, 2.5 * u)
        vise.ui.draw_line(x + half, y - half, x + half, y - half + arm, tint[2], tint[3], tint[4], 0.95, 2.5 * u)
        vise.ui.draw_line(x - half, y + half, x - half + arm, y + half, tint[2], tint[3], tint[4], 0.95, 2.5 * u)
        vise.ui.draw_line(x - half, y + half, x - half, y + half - arm, tint[2], tint[3], tint[4], 0.95, 2.5 * u)
        vise.ui.draw_line(x + half, y + half, x + half - arm, y + half, tint[2], tint[3], tint[4], 0.95, 2.5 * u)
        vise.ui.draw_line(x + half, y + half, x + half, y + half - arm, tint[2], tint[3], tint[4], 0.95, 2.5 * u)
    end

    if hud.hands_ok then
        local p = hud.power
        local hands = { { hud.lx * vw, hud.ly * vh, 1.0 }, { hud.rx * vw, hud.ry * vh, if hud.hammer then 1.8 else 1.0 } }
        for _, h in hands do
            local s = h[3]
            vise.ui.draw_rect(h[1] - (14 * p + 4) * s, h[2] - (14 * p + 4) * s, (28 * p + 8) * s, (28 * p + 8) * s, tint[2], tint[3], tint[4], 0.35, (14 * p + 4) * s)
            for _ = 1, 1 + math.floor(5 * p * s) do
                local a = math.random() * TWO_PI
                local r = (18 + math.random() * 70 * p) * s
                bolt(h[1], h[2], h[1] + math.cos(a) * r, h[2] + math.sin(a) * r, 1.2 + p, 0.6 + 0.4 * p)
            end
        end
    end

    if hud.bolt_ok then
        local x1, y1 = hud.bx * vw, hud.by * vh
        local x2, y2 = hud.tx * vw, hud.ty * vh
        local c = hud.charge
        bolt(x1, y1, x2, y2, (1.6 + 2.2 * c) * u, 0.55 + 0.45 * c)
        if c > 0.5 then
            bolt(x1, y1, x2, y2, 1.4 * u, 0.7)
        end
        local r = (20 + 10 * c) * u
        vise.ui.draw_rect(x2 - r, y2 - r, r * 2, r * 2, 0.4 + 0.6 * tint[2], 0.4 + 0.6 * tint[3], 0.4 + 0.6 * tint[4], 0.25 + 0.3 * c, r)
        -- the charge: a ring that closes around where the bolt will land
        ring(x2, y2, 34 * u, 1.0, 0.1, 0.16, 0.3, 0.55, 4 * u)
        if c >= 1.0 then
            local pulse = 0.75 + 0.25 * math.sin(clock * 18)
            ring(x2, y2, 34 * u, 1.0, 1.0, 1.0, 1.0, pulse, 4 * u)
            ring(x2, y2, 42 * u, 1.0, 0.5, 0.75, 1.0, 0.5 * pulse, 2 * u)
        else
            ring(x2, y2, 34 * u, c, 0.35 + 0.65 * tint[2], 0.35 + 0.65 * tint[3], 0.35 + 0.65 * tint[4], 0.95, 4 * u)
        end
    end

    -- the one he is locked on to: four corners that close in on them
    if fx_state.T.hud ~= nil and thor_on then
        local t = fx_state.T.hud
        local a = fx_state.T.a
        local x, y = t[1] * vw, t[2] * vh
        local r = (math.clamp(620 / math.max(t[3], 1), 16, 74) + 26 * (1 - a)) * u
        local l = r * 0.42
        for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
            local qx, qy = x + c[1] * r, y + c[2] * r
            vise.ui.draw_line(qx, qy, qx - c[1] * l, qy, 0, 0, 0, 0.5 * a, 5 * u)
            vise.ui.draw_line(qx, qy, qx, qy - c[2] * l, 0, 0, 0, 0.5 * a, 5 * u)
            vise.ui.draw_line(qx, qy, qx - c[1] * l, qy, 0.6 + 0.4 * tint[2], 0.6 + 0.4 * tint[3], 0.6 + 0.4 * tint[4], a, 2.5 * u)
            vise.ui.draw_line(qx, qy, qx, qy - c[2] * l, 0.6 + 0.4 * tint[2], 0.6 + 0.4 * tint[3], 0.6 + 0.4 * tint[4], a, 2.5 * u)
        end
    end

    -- meteor dive: streaks rushing up the edges of the screen
    if hud.diving then
        for _ = 1, 14 do
            local x = if math.random() < 0.5 then math.random() * vw * 0.22 else vw - math.random() * vw * 0.22
            local y = math.random() * vh
            local l = (60 + math.random() * 160) * u
            vise.ui.draw_line(x, y, x, y - l, 0.75, 0.88, 1.0, 0.35, 2 * u)
        end
    end

    -- the thrown hammer as a ball of lightning (only when the model copy didn't appear)
    if hud.proj_ok then
        local x, y = hud.px * vw, hud.py * vh
        vise.ui.draw_rect(x - 16 * u, y - 16 * u, 32 * u, 32 * u, 0.4, 0.65, 1.0, 0.4, 16 * u)
        vise.ui.draw_rect(x - 6 * u, y - 6 * u, 12 * u, 12 * u, 0.9, 0.96, 1.0, 1.0, 6 * u)
        for _ = 1, 4 do
            local a = math.random() * TWO_PI
            local r = (20 + math.random() * 30) * u
            bolt(x, y, x + math.cos(a) * r, y + math.sin(a) * r, 1.6 * u, 0.9)
        end
    end

    -- the lightning holding you up: a meter while you fly (and while it refills)
    if hud.flying or hud.energy < 0.999 then
        local w = 220 * u
        local x, y = (vw - w) / 2, vh * 0.9
        local e = hud.energy
        local low = hud.flying and e < 0.25
        local blink = if low then 0.55 + 0.45 * math.sin(clock * 16) else 1.0
        vise.ui.draw_rect(x - 4, y - 4, w + 8, 14 * u, 0.02, 0.03, 0.08, 0.7, 6)
        if low then
            vise.ui.draw_rect(x, y, w * e, 6 * u, 1.0, 0.45, 0.35, blink, 3)
        else
            vise.ui.draw_rect(x, y, w * e, 6 * u, 0.45, 0.75, 1.0, if hud.flying then 0.95 else 0.55, 3)
        end
    end

    -- jauge de puissance : +10 % par tranche de 10 %, surcharge divine a 100 %
    if thor_on and (hud.force > 0.005 or fx_state.super_t > 0) then
        local w = 220 * u
        local x, y = (vw - w) / 2, vh * 0.84
        local sup = fx_state.super_t > 0
        local f = if sup then 1.0 else math.clamp(hud.force, 0.0, 1.0)
        local pulse = 0.82 + 0.18 * math.sin(clock * (8.0 + f * 8.0))
        vise.ui.draw_rect(x - 4, y - 4, w + 8, 15 * u, 0.02, 0.03, 0.08, 0.78, 6)
        if sup then
            vise.ui.draw_rect(x, y, w, 7 * u, 1.0, 0.84, 0.25, pulse, 4)
            vise.ui.draw_text(x, y - 19 * u, "SURCHARGE DIVINE  " .. tostring(math.ceil(fx_state.super_t)) .. "s  TOUT x2.25", 1.0 * u, 0.86 * u, 0.3 * u, 0.98)
        else
            vise.ui.draw_rect(x, y, w * f, 7 * u, 0.35, 0.72, 1.0, pulse, 4)
            vise.ui.draw_text(x, y - 19 * u, "THUNDER POWER  " .. tostring(math.floor(f * 100 + 0.5)) .. "%", 0.72 * u, 0.78, 0.9, 0.95)
        end
    end

    -- hammer throw: a bar that fills while you hold the click
    if hud.smash > 0 then
        local w = 240 * u
        local x, y = (vw - w) / 2, vh * 0.72
        vise.ui.draw_rect(x - 4, y - 4, w + 8, 16 * u, 0.02, 0.03, 0.08, 0.75, 6)
        if hud.smash >= 1.0 then
            local pulse = 0.75 + 0.25 * math.sin(clock * 20)
            vise.ui.draw_rect(x, y, w, 8 * u, 1.0, 1.0, 1.0, pulse, 4)
        else
            vise.ui.draw_rect(x, y, w * hud.smash, 8 * u, 0.5, 0.78, 1.0, 0.95, 4)
        end
    end

    if hud.beam ~= nil then
        local w = 240 * u
        local x, y = (vw - w) / 2, vh * 0.72
        vise.ui.draw_rect(x - 4, y - 4, w + 8, 16 * u, 0.02, 0.03, 0.08, 0.75, 6)
        vise.ui.draw_rect(x, y, w * hud.beam, 8 * u, 0.7, 0.9, 1.0, 0.95, 4)
    end

    if hud.hold > 0 then
        local w = 260
        local x, y = (vw - w) / 2, vh * 0.78
        vise.ui.draw_rect(x - 4, y - 4, w + 8, 18, 0.02, 0.03, 0.08, 0.75, 6)
        vise.ui.draw_rect(x, y, w * hud.hold, 10, 0.4, 0.7, 1.0, 0.95, 5)
        local label = if thor_on then "LET THE THUNDER GO" else "GOD OF THUNDER"
        local lw = vise.ui.measure_text(label)
        vise.ui.draw_text((vw - lw) / 2, y - 30, label, 0.75, 0.88, 1.0, 1.0)
    end
    if hud.flash > 0 then
        vise.ui.draw_rect(0, 0, vw, vh, 0.85, 0.92, 1.0, math.min(0.85, hud.flash), 0)
    end
    if hud.fade > 0 then
        vise.ui.draw_rect(0, 0, vw, vh, 0.0, 0.0, 0.0, hud.fade, 0)
    end

    local M = fx_state.Menu
    if M.a > 0 or (thor_on and hint_left > 0) then
        local a = if M.a > 0 then M.a else math.min(1, hint_left)
        local full = M.a > 0
        local tab = if full then M.tab else 1
        local pushed = FONT ~= nil and vise.ui.push_font(FONT :: number)
        local w, h = 850, if full then 560 else 470
        local x, y = 40 - 30 * (1 - a), math.max(8, (vh - h) / 2)
        local r, g, b = 0.35 + 0.65 * tint[2], 0.35 + 0.65 * tint[3], 0.35 + 0.65 * tint[4]
        vise.ui.draw_rect(x, y, w, h, 0.02, 0.03, 0.06, 0.92 * a, 12)
        vise.ui.draw_rect(x, y, 6, h, tint[2], tint[3], tint[4], a, 3)
        vise.ui.draw_text(x + 26, y + 16, "THOR", 1, 1, 1, a)
        if full then
            for i, name in M.tabs do
                local tx = x + 130 + (i - 1) * 160
                if i == M.tab then
                    vise.ui.draw_rect(tx - 14, y + 10, vise.ui.measure_text(name) + 28, 36, tint[2], tint[3], tint[4], 0.35 * a, 8)
                end
                vise.ui.draw_text(tx, y + 16, name, 1, 1, 1, if i == M.tab then a else 0.5 * a)
            end
        end
        local top = y + 66
        if tab == 1 then
            for i, m in M.moves() do
                local ty = top + (i - 1) * 32
                vise.ui.draw_text(x + 26, ty, m[1], r, g, b, a)
                vise.ui.draw_text(x + 290, ty, m[2], 0.88, 0.91, 0.96, a)
            end
        else
            local list = if tab == 2 then M.actions else M.settings
            for i = 1, #list + 1 do
                local ty = top + (i - 1) * 40
                if i == M.row then
                    vise.ui.draw_rect(x + 14, ty - 5, w - 28, 36, 1, 1, 1, 0.12 * a, 8)
                end
                local s = list[i]
                if s == nil then
                    vise.ui.draw_text(x + 26, ty, if tab == 2 then "Put all keys back" else "Put all settings back", 0.7, 0.74, 0.8, a)
                else
                    vise.ui.draw_text(x + 26, ty, s[2], 1, 1, 1, a)
                    local v = if tab == 3 then M.value(s) elseif M.wait == i then "press a key..." else fx_state.K.name(s[1])
                    if tab == 3 and i == M.row then
                        v = "<  " .. v .. "  >"
                    end
                    local vwid = vise.ui.measure_text(v)
                    local pulse = if M.wait == i and tab == 2 then 0.6 + 0.4 * math.sin(clock * 8) else 1.0
                    vise.ui.draw_text(x + w - 30 - vwid, ty, v, r, g, b, a * pulse)
                end
            end
        end
        if full then
            local line = "Q / E or LB / RB  tabs      " .. fx_state.K.name("menu") .. "  close"
            if tab == 2 then
                line = if M.wait ~= nil then "Press the new key now      Esc  cancel" else "Up / Down      Enter  change key      " .. line
                if M.wait == nil and M.row == 2 and fx_state.C.keys.storm ~= 0 then
                    line = "Delete  back to tapping " .. fx_state.K.name("summon")
                end
            elseif tab == 3 then
                local s = M.settings[M.row]
                if s ~= nil and s[3] ~= "" then
                    line = s[3] .. "      LB / RB or Q / E  tabs"
                else
                    line = "Up / Down      Left / Right  change      " .. line
                end
            end
            if M.toast_t > 0 then
                line = M.toast
            end
            vise.ui.draw_rect(x + 20, y + h - 50, w - 40, 1, 1, 1, 1, 0.15 * a, 0)
            vise.ui.draw_text(x + 26, y + h - 38, line, 0.62, 0.68, 0.76, a)
        end
        if pushed then
            vise.ui.pop_font()
        end
    end

    -- Panneau des touches et des temps de recharge : visible uniquement en forme de Thor, PAGE UP pour le masquer.
    if thor_on and fx_state.keys_panel and M.a <= 0 then
        if not fx_state._panel_log then
            fx_state._panel_log = true
            vise.log("thor: keys panel is drawing (Home toggles it)")
        end
        local pp = FONT ~= nil and vise.ui.push_font(FONT :: number)
        local kn = fx_state.K.name
        local rows: { { any } } = {
            { "Fleche BAS", "Vortex : attire tout, puis tout explose", fx_state.vortex_cd, 9.0 },
            { "Fleche GAUCHE", "Teleport eclair au repere GPS", fx_state.teleport_cd, 3.0 },
            { "R3 / DPAD haut", "Rafale divine : onde electrique", fx_state.divine_cd, 2.4 },
            { "B", "Chaos : les PNJ se battent entre eux (80 m)", fx_state.chaos_cd, 20.0 },
            { "Y", "Capture : eclair 100 m, PNJ menottes et levites a 2 m", 0, 0 },
            { "Automatique", "Champ de force : se charge au combat, repousse voitures et PNJ", 0, 0 },
            { "Appui bref " .. kn("summon"), "Tempete d'Asgard : le ciel tombe", ult_cd, ULT_COOLDOWN },
            { "Maintenir " .. kn("summon"), "Devenir Thor / redevenir humain", 0, 0 },
            { kn("strike") .. " / Backspace", "Combo marteau ; 3e coup = ecrasement", 0, 0 },
            { "Maintenir " .. kn("throw"), "Lancer charge : eclair en chaine", 0, 0 },
            { "Lancer vers le ciel", "Devastation aerienne autour de Thor (selon la jauge)", 0, 0 },
            { kn("aim"), "Foudre au point vise", 0, 0 },
            { kn("aim") .. " + " .. kn("throw"), "Le rayon de la foudre", 0, 0 },
            { "Maintenir " .. kn("fly"), "Voler ; lâcher = flotter", 0, 0 },
            { kn("boost") .. " + " .. kn("fly"), "Boost supersonique", 0, 0 },
            { kn("throw") .. " en l'air", "Plongee meteor au sol", 0, 0 },
            { "PAGE UP / Home", "Afficher / masquer ce panneau", 0, 0 },
        }
        local px, py, pw = 24, 236, 730
        local ph = 44 + #rows * 26
        vise.ui.draw_rect(px - 12, py - 16, pw + 24, ph + 20, 0.02, 0.04, 0.09, 0.78, 8)
        vise.ui.draw_rect(px - 12, py - 16, 5, ph + 20, tint[2], tint[3], tint[4], 0.95, 3)
        vise.ui.draw_text(px + 6, py - 8, "TOUCHES DE THOR   -   temps de recharge", 0.72, 0.86, 1.0, 0.95)
        for i, row in rows do
            local ty = py + 24 + (i - 1) * 26
            local ready = row[3] <= 0
            vise.ui.draw_text(px + 6, ty, row[1], 0.55 + 0.45 * tint[2], 0.6 + 0.4 * tint[3], 0.75 + 0.25 * tint[4], 0.95)
            vise.ui.draw_text(px + 205, ty, row[2], 0.85, 0.88, 0.93, if ready then 0.95 else 0.55)
            if row[4] > 0 then
                if ready then
                    vise.ui.draw_text(px + pw - 50, ty, "PRET", 0.45, 1.0, 0.6, 0.95)
                else
                    vise.ui.draw_text(px + pw - 78, ty, string.format("%.1fs", row[3]), 1.0, 0.72, 0.35, 0.9)
                    local frac = 1.0 - math.clamp(row[3] / row[4], 0.0, 1.0)
                    vise.ui.draw_rect(px + pw - 80, ty + 19, 72 * frac, 3, 0.35, 0.6, 1.0, 0.85, 2)
                end
            end
        end
        if pp then
            vise.ui.pop_font()
        end
    end
    if not thor_on then
        return
    end

    if title_left > 0 then
        local a = math.min(1.0, title_left)
        local pushed = FONT_BIG ~= nil and vise.ui.push_font(FONT_BIG :: number)
        local tw = vise.ui.measure_text(title_text)
        vise.ui.draw_text((vw - tw) / 2 + 3, vh * 0.26 + 3, title_text, 0, 0, 0, 0.6 * a)
        vise.ui.draw_text((vw - tw) / 2, vh * 0.26, title_text, 0.72, 0.88, 1.0, a)
        if pushed then
            vise.ui.pop_font()
        end
    end

    local pushed = FONT ~= nil and vise.ui.push_font(FONT :: number)
    local x, y = 24, 150
    if M.a <= 0 and hint_left <= 0 then
        local line = if hud.hammer then "THOR  +  MJOLNIR" else "THOR"
        line ..= "    " .. fx_state.K.name("menu") .. "  /  Menu"
        if hud.speed > 0 then
            line ..= string.format("   %d km/h", math.floor(hud.speed * 3.6))
        end
        local tw, th = vise.ui.measure_text(line)
        local w = math.max(tw + 30, 150)
        vise.ui.draw_rect(x, y, w, th + 24, 0.02, 0.04, 0.09, 0.72, 8)
        vise.ui.draw_rect(x, y, 5, th + 24, 0.4, 0.7, 1.0, 0.9, 3)
        vise.ui.draw_text(x + 15, y + 7, line, 0.8, 0.9, 1.0, 0.95)
        -- Storm of Asgard meter (full = tap END)
        local bw = w - 30
        vise.ui.draw_rect(x + 15, y + th + 13, bw, 5, 0.1, 0.14, 0.22, 0.9, 2)
        if hud.ult >= 1.0 then
            local pulse = 0.7 + 0.3 * math.sin(clock * 6)
            vise.ui.draw_rect(x + 15, y + th + 13, bw, 5, 0.75, 0.9, 1.0, pulse, 2)
        else
            vise.ui.draw_rect(x + 15, y + th + 13, bw * hud.ult, 5, 0.35, 0.6, 1.0, 0.95, 2)
        end
    end

    if pushed then
        vise.ui.pop_font()
    end
end)

vise.log("thor: ready (hold END = GOD OF THUNDER)")
