-- THOR ARMOR: Astra's Storm Armor and cape on the player.
--
-- The game takes no new clothes from a mod, so the armour is worn as 13 rigid pieces, each its
-- own model (mods/stream/addon/storm_*.zdr + .ztyp, streamed by vise-vfs) pinned to the bone of
-- the body part it covers: chest, hips, upper arms, forearms, thighs, shins, boots, and the cape
-- (a collar on the upper spine and 12 hinged strips below it, hung as cloth: see "the cape"). Each piece was cut from Astra's fitted armour and written in the frame of
-- its bone, so it is pinned with no offset and no turn and sits where Astra fitted it.
-- Bone numbers are the game skeleton's own order (the same numbers lib/body_prop finds).
--
-- On while you are Thor ("thor:state" from thor.luau): the pieces are fetched hidden while you
-- charge, and shown during the blackout of the summoning, so you land wearing it.

local ATTACH_SIG = "h,h,i32,v3,v3,b,b,b,b,i32->"
local FETCH_AFTER = 2.6 -- seconds after "thor on": start bringing the pieces in (hidden)
local SHOW_AFTER = 7.5 -- seconds after "thor on": the screen is black here, the armour goes on
local PIECES: { { any } } = {
    { "storm_chest", 112 }, -- SKEL_Spine3
    { "storm_collar", 115 }, -- SKEL_Spine6, the part of the cape that never moves
    { "storm_hips", 1 }, -- SKEL_Pelvis
    { "storm_upperarm_l", 117 }, { "storm_upperarm_r", 325 },
    { "storm_forearm_l", 118 }, { "storm_forearm_r", 326 },
    { "storm_thigh_l", 2 }, { "storm_thigh_r", 39 },
    { "storm_shin_l", 3 }, { "storm_shin_r", 40 },
    { "storm_boot_l", 4 }, { "storm_boot_r", 41 },
    -- Not armour: the stock action camera (6 x 8 x 8 cm) the pieces borrow their colours from,
    -- worn inside the chest where it can't be seen. Seen in game 12/20/2026: the armour had its
    -- colours at the landing and turned plain white after flying away. The colour chart belongs
    -- to this prop; one of them always with you keeps it loaded.
    { "prop_am_camera_action_01a", 112 },
}
local STRIPS = 12
for i = 1, STRIPS do
    table.insert(PIECES, { string.format("storm_cape%02d", i), 115, i })
end

type Piece = { name: string, bone: number, model: any, h: string?, asked_t: number, at: { number }, tries: number, rest: number, shown: boolean, strip: number? }
local pieces: { Piece } = {}
local thor_on = false
local on_for = 0.0
local clock = 0.0
local cape: any = { q = nil, old = nil, len = {}, dir = {}, at = nil, v = { 0.0, 0.0, 0.0 }, t = 0.0 }
local missing_t = 0.0 -- how long the game has not known the models (files not installed)
local worn_on: string? = nil -- the ped the pieces are pinned to
local next_ask = 0.0
local check_t = 0.0
local hashes_ok: boolean? = nil
local said: { [string]: boolean } = {}

local function say(key: string, line: string)
    if not said[key] then
        said[key] = true
        vise.log("thor_armor: " .. line)
    end
end

local function call(name: string, sig: string, ...): (boolean, ...any)
    return pcall(vise.native.call, name, sig, ...)
end

local function ok_handle(h: any): boolean
    return type(h) == "string" and vise.native.handle_valid(h)
end

local function exists(h: string?): boolean
    if h == nil or not ok_handle(h) then
        return false
    end
    local ok, yes = call("ENTITY::DOES_ENTITY_EXIST", "h->b", h)
    return ok and yes == true
end

local function take_off()
    for _, p in pieces do
        local h = p.h
        p.h = nil
        p.asked_t = -100.0
        p.tries, p.rest = 0, 0.0
        p.shown = false
        if h ~= nil and exists(h) then
            call("ENTITY::DETACH_ENTITY", "h,b,b->", h, false, false)
            call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(h))
        end
    end
    worn_on = nil
    cape.q, cape.old, cape.at, cape.v = nil, nil, nil, { 0.0, 0.0, 0.0 }
end

-- a piece comes from VISE::_CREATE_OBJECT, which gives no handle: it is asked for at a spot and
-- then looked for there by its model
local function find(p: Piece): string?
    for _, mission in { true, false } do
        local ok, h = call("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", p.at[1], p.at[2], p.at[3], 2.0, p.model, 0, mission)
        if ok and ok_handle(h) and exists(h) then
            local got, is = call("ENTITY::GET_ENTITY_MODEL", "h->u64", h)
            if got and type(is) == "string" and string.upper(is) == string.upper(tostring(p.model)) then
                return h
            end
        end
    end
    return nil
end

-- where each strip of the cape hangs, in the frame of the upper spine (collar edge down to the hem)
type V3 = { number }
local HINGES: { V3 } = {
    { -0.2127, -0.0248, 0.0 },
    { -0.3071, 0.0113, 0.0 },
    { -0.4038, 0.0437, 0.0 },
    { -0.5033, 0.0717, 0.0 },
    { -0.6034, 0.0987, 0.0 },
    { -0.7045, 0.1243, 0.0 },
    { -0.8119, 0.1400, 0.0 },
    { -0.9175, 0.1585, 0.0 },
    { -1.0222, 0.1784, 0.0 },
    { -1.1342, 0.1869, 0.0 },
    { -1.2478, 0.1929, 0.0 },
    { -1.3622, 0.1977, 0.0 },
    { -1.4733, 0.2076, 0.0 },
}

local function pin(p: Piece, ped: string): boolean
    local o = if p.strip ~= nil then HINGES[p.strip :: number] else { 0.0, 0.0, 0.0 }
    local ok = call("ENTITY::ATTACH_ENTITY_TO_ENTITY", ATTACH_SIG, p.h, ped, p.bone, o[1], o[2], o[3], 0.0, 0.0, 0.0, false, false, false, false, 2)
    return ok
end

-- ---------------------------------------------------------------- the cape
-- A chain of points hung from the collar, moved like cloth: weight, wind (the storm's, and your
-- own speed), the body it can't go through. Every strip is then turned to lie along its stretch of
-- the chain and pinned there again, in the frame of the upper spine. The game reads a pin's offset
-- in the bone's frame and its turn as radians about Y, then X, then Z (measured in game).
local BACK = { -0.5397, -0.8419, 0.0 } -- straight out of his back, in the bone's frame
local BODY = { 115, 1, 3, 4, 40, 41 } -- upper spine, hips, left calf + foot, right calf + foot

local function dot(a: V3, b: V3): number
    return a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
end
local function plus(a: V3, b: V3, k: number): V3
    return { a[1] + b[1] * k, a[2] + b[2] * k, a[3] + b[3] * k }
end
local function unit(a: V3): (V3, number)
    local l = math.sqrt(dot(a, a))
    if l < 1e-6 then
        return { 0.0, 0.0, -1.0 }, 0.0
    end
    return { a[1] / l, a[2] / l, a[3] / l }, l
end
local function cross(a: V3, b: V3): V3
    return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] }
end
for i = 1, STRIPS do
    cape.dir[i], cape.len[i] = unit(plus(HINGES[i + 1], HINGES[i], -1))
end
local function v3_of(name: string, sig: string, ...): V3?
    local ok, x, y, z = call(name, sig, ...)
    if ok and type(x) == "number" and type(y) == "number" and type(z) == "number" and x == x and y == y and z == z then
        return { x, y, z }
    end
    return nil
end

local function cape_tick(ped: string, collar: string, dt: number)
    local OFF = "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS"
    local o, ox, oy, oz = v3_of(OFF, "h,v3->v3", collar, 0.0, 0.0, 0.0), v3_of(OFF, "h,v3->v3", collar, 1.0, 0.0, 0.0),
        v3_of(OFF, "h,v3->v3", collar, 0.0, 1.0, 0.0), v3_of(OFF, "h,v3->v3", collar, 0.0, 0.0, 1.0)
    if o == nil or ox == nil or oy == nil or oz == nil then
        say("capeframe", "can't read the collar's place, the cape hangs still")
        return
    end
    local X, Y, Z = unit(plus(ox, o, -1)), unit(plus(oy, o, -1)), unit(plus(oz, o, -1))
    local function out(a: V3): V3 -- a direction of the bone, in the world
        return { X[1] * a[1] + Y[1] * a[2] + Z[1] * a[3], X[2] * a[1] + Y[2] * a[2] + Z[2] * a[3], X[3] * a[1] + Y[3] * a[2] + Z[3] * a[3] }
    end
    local function into(a: V3): V3
        return { dot(X, a), dot(Y, a), dot(Z, a) }
    end
    local hang = out(HINGES[1])
    local top = plus(o, hang, 1)
    local back = out(BACK)
    cape.t += dt

    -- how fast you go: a jump of the whole body (a teleport) is not speed
    local go = { 0.0, 0.0, 0.0 }
    if cape.at ~= nil then
        go = plus({ 0.0, 0.0, 0.0 }, plus(top, cape.at, -1), 1 / dt)
        if dot(go, go) > 220 * 220 then
            go = cape.v
        end
    end
    cape.at = top
    local ok_f, foot = call("PED::IS_PED_ON_FOOT", "h->b", ped)
    if ok_f and foot == false then
        go = { 0.0, 0.0, 0.0 } -- in a car there is no wind
    end
    local was = cape.v
    cape.v = plus(was, plus(go, was, -1), 1 - math.exp(-dt * 14))
    local pull = plus({ 0.0, 0.0, 0.0 }, plus(cape.v, was, -1), -1 / dt) -- it lags behind when you speed up
    local pl = math.sqrt(dot(pull, pull))
    if pl > 22 then
        pull = plus({ 0.0, 0.0, 0.0 }, pull, 22 / pl)
    end
    local speed = math.sqrt(dot(cape.v, cape.v))
    local gust = 0.9 + 0.7 * math.sin(cape.t * 0.83) + 0.4 * math.sin(cape.t * 2.17 + 1)
    local wind = plus({ gust * 0.8, gust * 0.6, 0.0 }, cape.v, if speed > 17 then -17 / speed else -1)
    local blow = math.sqrt(dot(wind, wind))

    -- the body, relative to where the cape hangs
    local parts: { V3 } = {}
    for i, b in BODY do
        local p = v3_of("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", ped, b)
        if p == nil or math.abs(p[1] - top[1]) > 3 or math.abs(p[2] - top[2]) > 3 or math.abs(p[3] - top[3]) > 3 then
            parts = {}
            break
        end
        parts[i] = plus(p, top, -1)
    end
    local limbs = {}
    if #parts == 6 then
        for _, l in { { 1, 2, 0.195 }, { 2, 3, 0.16 }, { 3, 4, 0.12 }, { 2, 5, 0.16 }, { 5, 6, 0.12 } } do
            local a = parts[l[1]]
            local u, n = unit(plus(parts[l[2]], a, -1))
            local face, fl = unit(plus(back, u, -dot(back, u)))
            if fl > 0.25 and n > 0.05 then
                table.insert(limbs, { a = a, u = u, n = n, face = face, r = l[3] })
            end
        end
    end
    local floor = -100.0
    if #parts == 6 and X[3] > 0.4 then
        floor = math.min(parts[4][3], parts[6][3]) - 0.09
    end

    local q, old = cape.q, cape.old
    if q == nil then
        q, old = {}, {}
        for i = 1, STRIPS do
            q[i] = out(plus(HINGES[i + 1], HINGES[1], -1))
            old[i] = q[i]
        end
        cape.q, cape.old = q, old
    end
    local steps = math.clamp(math.ceil(dt * 120), 1, 8)
    local h = dt / steps
    local d0 = out(cape.dir[1])
    for _ = 1, steps do
        cape.w = (cape.w or 0.0) + h * (5.0 + 0.75 * blow)
        for i = 1, STRIPS do
            local p = q[i]
            local v = plus({ 0.0, 0.0, 0.0 }, plus(p, old[i], -1), 1 / h)
            local u = i / STRIPS
            local wave = math.sin(cape.w - i * 0.62) * (0.4 + 1.15 * math.min(blow, 7) + 0.25 * math.max(blow - 7, 0)) * u
            local roll = math.sin(cape.w * 0.57 - i * 0.4 + 1) * (0.15 + 0.38 * blow) * u
            local a = plus(plus(pull, back, wave), Z, roll)
            a = { a[1] + 1.75 * (wind[1] - v[1]), a[2] + 1.75 * (wind[2] - v[2]), a[3] - 9.81 + 1.75 * (wind[3] - v[3]) }
            old[i] = p
            q[i] = plus(plus(p, v, h * 0.992), a, h * h)
        end
        -- from the collar down: off the body, not bent too sharply, never stretched
        local prev, before, lean = { 0.0, 0.0, 0.0 }, d0, 0.0
        for i = 1, STRIPS do
            local p = q[i]
            local worst, by = 0.0, nil
            for _, l in limbs do
                local rel = plus(p, l.a, -1)
                local t = dot(rel, l.u)
                if t > -0.08 and t < l.n + 0.08 then
                    local gap = l.r - dot(rel, l.face)
                    if gap > worst then
                        worst, by = gap, l
                    end
                end
            end
            if by ~= nil then
                p = plus(p, by.face, math.min(worst, 0.35))
            end
            for k = 3, #parts do -- a knee or a heel kicked up behind him
                local rel = plus(p, parts[k], -1)
                local deep = dot(rel, back)
                local off = plus(rel, back, -deep)
                if deep < 0.13 and deep > -0.45 and dot(off, off) < 0.04 then
                    p = plus(p, back, 0.13 - deep)
                end
            end
            if p[3] < floor then
                p = { p[1], p[2], floor }
            end
            local d = unit(plus(p, prev, -1))
            local side = math.clamp(dot(d, Z), math.max(-0.42, lean - 0.055), math.min(0.42, lean + 0.055))
            local flat = unit(plus(d, Z, -dot(d, Z)))
            local base = unit(plus(before, Z, -dot(before, Z)))
            local most = if i == 1 then 0.60 else 0.34
            local c = math.clamp(dot(flat, base), -1, 1)
            if c < math.cos(most) then
                local sgn = if dot(cross(base, flat), Z) >= 0 then 1 else -1
                flat = plus(plus({ 0.0, 0.0, 0.0 }, base, math.cos(most)), cross(Z, base), sgn * math.sin(most))
            end
            d = plus(plus({ 0.0, 0.0, 0.0 }, flat, math.sqrt(1 - side * side)), Z, side)
            q[i] = plus(prev, d, cape.len[i])
            prev, before, lean = q[i], d, side
        end
    end

    local from = { 0.0, 0.0, 0.0 }
    for _, p in pieces do
        local i = p.strip
        if i == nil then
            continue
        end
        local start = if i == 1 then from else q[i - 1]
        local d = into((unit(plus(q[i], start, -1))))
        local s = unit(plus({ 0.0, 0.0, 1.0 }, d, -d[3]))
        local n = cross(d, s)
        local d1 = cape.dir[i]
        local n1 = cross(d1, { 0.0, 0.0, 1.0 })
        -- the turn that takes the strip as it was cut (d1, z, n1) to where the cloth is (d, s, n)
        local function m(r: number, c: number): number
            return d[r] * d1[c] + (if c == 3 then s[r] else 0.0) + n[r] * n1[c]
        end
        local h = p.h
        if h ~= nil then
            local at = plus(HINGES[1], into(start), 1)
            call("ENTITY::ATTACH_ENTITY_TO_ENTITY", ATTACH_SIG, h, ped, p.bone, at[1], at[2], at[3],
                math.asin(math.clamp(m(3, 2), -1, 1)), math.atan2(-m(3, 1), m(3, 3)), math.atan2(-m(1, 2), m(2, 2)),
                false, false, false, false, 2)
        end
    end
    say("cape", "the cape is hanging as cloth (" .. STRIPS .. " strips)")
end

vise.events.on("thor:state", function(payload)
    if type(payload) == "table" and type(payload.on) == "boolean" and payload.on ~= thor_on then
        thor_on = payload.on
        on_for = 0.0
        vise.log("thor_armor: Thor " .. (if thor_on then "on, the armour goes on in the blackout" else "off, the armour comes off"))
    end
end)

vise.on_tick(function(dt: number)
    if not vise.native.available() then
        return
    end
    dt = math.clamp(if dt > 0 then dt else 1 / 60, 0.001, 0.1)
    clock += dt
    if hashes_ok == nil then
        hashes_ok = true
        for _, def in PIECES do
            local ok, m = pcall(vise.mm3_64, def[1])
            if not ok or m == nil then
                hashes_ok = false
                break
            end
            table.insert(pieces, { name = def[1], bone = def[2], model = m, h = nil, asked_t = -100.0, at = { 0.0, 0.0, 0.0 }, tries = 0, rest = 0.0, shown = false, strip = def[3] })
        end
        if not hashes_ok then
            vise.log("thor_armor: this VISE can't name a streamed model (vise.mm3_64), no armour")
        end
    end
    if hashes_ok ~= true then
        return
    end
    if thor_on then
        on_for += dt
    end
    if not thor_on or on_for < FETCH_AFTER then
        if worn_on ~= nil or next_ask > 0 then
            take_off()
            next_ask = 0.0
        end
        return
    end
    local ok_p, ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if not ok_p or not ok_handle(ped) then
        return
    end
    local ok_c, px, py, pz = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    if not ok_c or type(px) ~= "number" or type(py) ~= "number" or type(pz) ~= "number" then
        return
    end
    local show = on_for >= SHOW_AFTER
    local repin = worn_on ~= ped -- another body (a character switch): everything goes onto it
    worn_on = ped
    check_t -= dt
    local check = check_t <= 0
    if check then
        check_t = 0.5
    end

    local have, want = 0, 0
    local collar: string? = nil
    -- does the game know the models at all? Not without vise-vfs and the mods folder: say so on screen
    if check and pieces[1].h == nil then
        local ok_v, known = call("STREAMING::IS_MODEL_VALID", "u64->b", pieces[1].model)
        missing_t = if ok_v and known == false then missing_t + 0.5 else 0.0
        if missing_t >= 2 then
            say("missing", "the game doesn't know storm_chest: vise-vfs or the mods/stream/addon folder is missing")
        end
    elseif pieces[1].h ~= nil then
        missing_t = 0.0
    end
    for i, p in pieces do
        want += 1
        if p.h ~= nil and not exists(p.h) then
            p.h = nil
            p.shown = false
        end
        local h = p.h
        if h == nil then
            if clock - p.asked_t <= 4.0 then
                local got = find(p)
                if got ~= nil then
                    p.h = got
                    p.tries = 0
                    call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", got, false, false, false)
                    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", got, show)
                    p.shown = show
                    pin(p, ped)
                end
            elseif clock >= next_ask and clock >= p.rest then
                if p.tries >= 5 then
                    p.tries, p.rest = 0, clock + 12 -- a slow disk or a busy game: never given up on
                    say("late" .. p.name, p.name .. " did not arrive after 5 tries, asked again every 12 s")
                else
                    -- one piece at a time, each at its own spot above you so they are told apart
                    p.at = { px + ((i - 1) % 4 - 1.5) * 0.9, py + math.floor((i - 1) / 4) * 0.9 - 0.9, pz + 6.0 }
                    local ok, queued = call("VISE::_CREATE_OBJECT", "u64,v3,b->i32", p.model, p.at[1], p.at[2], p.at[3], false)
                    next_ask = clock + 0.12
                    if ok and queued == 0 then
                        next_ask = clock + 1.0 -- the game was busy: asked again soon
                    else
                        p.asked_t = clock
                        p.tries += 1
                        say("asked", "asking the game for the armour and cape pieces (" .. tostring(ok) .. " " .. tostring(queued) .. ")")
                    end
                end
            end
        else
            have += 1
            if p.name == "storm_collar" then
                collar = h
            end
            if p.strip ~= nil and cape.q ~= nil and not repin then
                -- hung as cloth below
            elseif repin then
                pin(p, ped)
            elseif check then
                local ok_a, on = call("ENTITY::IS_ENTITY_ATTACHED_TO_ENTITY", "h,h->b", h, ped)
                if not (ok_a and on == true) then
                    pin(p, ped)
                end
            end
            if p.shown ~= show then
                p.shown = show
                call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, show)
            end
        end
    end
    if collar ~= nil then
        cape_tick(ped, collar, dt)
    end
    if have == want and want > 0 then
        say("all", string.format("all %d pieces are pinned on (armour, cape and the colour source)", have))
        if show then
            say("shown", "the armour is showing")
        end
    end
end)

vise.ui.on_hud(function()
    if not thor_on or missing_t < 2 or on_for < SHOW_AFTER or on_for > SHOW_AFTER + 14 then
        return
    end
    local vw, vh = vise.ui.viewport_size()
    local lines = { "THOR: the armor and hammer files are missing", "Copy the mod's \"mods\" folder next to the game's runner exe,", "check that vise-vfs is in your plugins folder, then restart the game." }
    local y = vh * 0.14
    vise.ui.draw_rect(vw / 2 - 330, y - 14, 660, 104, 0.02, 0.04, 0.09, 0.88, 10)
    for i, line in lines do
        local w = vise.ui.measure_text(line)
        vise.ui.draw_text((vw - w) / 2, y + (i - 1) * 27, line, 1, if i == 1 then 0.75 else 0.95, if i == 1 then 0.35 else 1, 1)
    end
end)

vise.on_unload(function(_reason)
    take_off()
end)

vise.log("thor_armor: ready (Astra's Storm Armor with a cloth cape, while you are Thor)")
