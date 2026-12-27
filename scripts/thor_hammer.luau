-- THOR HAMMER: Astra's Mjolnir (forged steel, gold knotwork, blue stone, leather grip) in place
-- of the look of the game's sledgehammer.
--
-- The sledgehammer stays the real weapon: the game still swings it, throws it and hits with it,
-- and thor.luau still follows it. This script only changes what you SEE: the model
-- (mods/stream/addon/thor_hammer.zdr + .ztyp, streamed by vise-vfs) is moved to where the
-- sledgehammer is every tick (same place, same turn), and the sledgehammer is made invisible.
-- The model was built in the sledgehammer's own space (grip at its grip, head up its handle), so
-- no offset and no turn are needed, and it goes wherever the sledgehammer goes: in the hand,
-- through the air, back.
--
-- On while you are Thor ("thor:state" from thor.luau), off when the thunder fades.

local MODEL_NAME = "thor_hammer"
local SLEDGE = 0x027DF103 -- the weapon thor.luau hands you as Mjolnir
local ATTACH_SIG = "h,h,i32,v3,v3,b,b,b,b,i32->"

local model: any = nil
local thor_on = false
local clock = 0.0
local prop: string? = nil -- Astra's hammer
local parent: string? = nil -- the sledgehammer it is pinned on
local asked_t = -100.0
local asked_at = { 0.0, 0.0, 0.0 }
local tries = 0
local gave_up = false
local pin_t = 0.0
local in_fist = false -- pinned to the hand right now
-- Map the model handle (+Z) to the index-finger side (+Y) of PH_R_Hand.
local GRIP_X = -math.pi / 2
local HAND_BONE = 371 -- PH_R_Hand in the game skeleton's own bone order
local said: { [string]: boolean } = {}

local function say(key: string, line: string)
    if not said[key] then
        said[key] = true
        vise.log("thor_hammer: " .. line)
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

local function pos_of(h: string): (number?, number?, number?)
    local ok, x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, true)
    if ok and type(x) == "number" and type(y) == "number" and type(z) == "number" then
        return x, y, z
    end
    return nil, nil, nil
end

local function show(h: string?, on: boolean)
    if h ~= nil and exists(h) then
        call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, on)
    end
end

local function drop_prop()
    local p = prop
    prop = nil
    if p ~= nil and exists(p) then
        call("ENTITY::DETACH_ENTITY", "h,b,b->", p, false, false)
        call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(p))
    end
end

local function all_off()
    show(parent, true) -- the sledgehammer shows again
    parent = nil
    drop_prop()
    asked_t = -100.0
end

-- the sledgehammer in the player's hand right now, if that is what is in it
local function in_hand(ped: string): string?
    local ok, w = call("WEAPON::GET_SELECTED_PED_WEAPON", "h->u32", ped)
    if not ok or type(w) ~= "number" then
        return nil
    end
    if w < 0 then
        w += 0x100000000
    end
    if w ~= SLEDGE then
        return nil
    end
    for _, point in { 0, 1 } do
        local ok_e, h = call("WEAPON::GET_CURRENT_PED_WEAPON_ENTITY_INDEX", "h,i32->h", ped, point)
        if ok_e and ok_handle(h) and exists(h) then
            return h
        end
    end
    return nil
end

-- Astra's hammer comes from VISE::_CREATE_OBJECT, which gives no handle: it is asked for at a
-- spot and then looked for there by its model.
local function find_prop(): string?
    for _, mission in { true, false } do
        local ok, h = call("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h", asked_at[1], asked_at[2], asked_at[3], 1.5, model, 0, mission)
        if ok and ok_handle(h) and exists(h) then
            local got, is = call("ENTITY::GET_ENTITY_MODEL", "h->u64", h)
            if got and type(is) == "string" and string.upper(is) == string.upper(tostring(model)) then
                return h
            end
        end
    end
    return nil
end

local projectile: any = nil
local next_ready = 0
-- the hammer going round on its strap (thor.luau): how far round it is, nil = held still
local whirl: number? = nil
vise.events.on("thor:whirl", function(p)
    local was = whirl
    whirl = if type(p) == "table" and type(p.angle) == "number" then p.angle else nil
    if was ~= nil and whirl == nil then
        in_fist = false -- pinned straight again on the next tick
    end
end)
vise.events.on("thor:projectile", function(p)
    if type(p) ~= "table" then return end
    if p.active == true and thor_on then
        projectile = p
        projectile.deadline = clock + 0.3
    else
        projectile = nil
    end
end)

vise.events.on("thor:state", function(p)
    if type(p) == "table" and type(p.on) == "boolean" and p.on ~= thor_on then
        thor_on = p.on
        projectile = nil
        whirl = nil
        tries = 0
        vise.log("thor_hammer: Thor " .. (if thor_on then "on" else "off, the sledgehammer shows as itself again"))
    end
end)

vise.on_tick(function(dt: number)
    if not vise.native.available() then
        return
    end
    dt = math.clamp(if dt > 0 then dt else 1 / 60, 0.001, 0.1)
    clock += dt
    if model == nil then
        local ok, m = pcall(vise.mm3_64, MODEL_NAME)
        if not ok or m == nil then
            say("hash", "this VISE can't name a streamed model (vise.mm3_64), the sledgehammer keeps its look")
            gave_up = true
            return
        end
        model = m
    end
    if not thor_on or gave_up then
        if parent ~= nil or prop ~= nil then
            all_off()
        end
        return
    end
    local ok_p, ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if not ok_p or not ok_handle(ped) then
        return
    end

    -- which sledgehammer carries the look: the one in the hand, else the one that was (thrown,
    -- flying, lying out there) for as long as it exists
    local held = in_hand(ped)
    local target = held
    if target == nil and parent ~= nil and exists(parent) then
        target = parent
    end
    if target == nil then
        -- no hammer anywhere just now (between the old one going and the new one arriving)
        parent = nil
        if prop ~= nil then
            if exists(prop) then
                show(prop, false)
            else
                prop = nil
            end
        end
        return
    end

    if prop ~= nil and not exists(prop) then
        prop = nil
    end
    if prop == nil then
        if clock - asked_t > 4.0 then
            if tries >= 5 then
                -- a slow disk or a busy game: the sledgehammer shows meanwhile, asked again in a while
                tries = 0
                asked_t = clock + 8
                show(target, true)
                say("late", "the model did not arrive after 5 tries, asked again every 12 s")
                return
            end
            local x, y, z = pos_of(ped)
            if x == nil then
                return
            end
            asked_at = { x :: number, y :: number, (z :: number) + 1.6 }
            asked_t = clock
            local ok, queued = call("VISE::_CREATE_OBJECT", "u64,v3,b->i32", model, asked_at[1], asked_at[2], asked_at[3], false)
            if ok and queued == 0 then
                asked_t = clock - 2.5 -- the game was busy: asked again soon
            else
                tries += 1
                say("asked", "asked the game for Astra's hammer (" .. tostring(ok) .. " " .. tostring(queued) .. ")")
            end
        else
            local h = find_prop()
            if h ~= nil then
                prop = h
                tries = 0
                call("ENTITY::SET_ENTITY_COLLISION", "h,b,b,b->", h, false, false, false)
                say("came", "Astra's hammer is in the world")
            end
        end
        return -- until it is there the sledgehammer shows as itself
    end

    -- Astra's hammer is put where the sledgehammer is, every tick: same place, same turn. It is
    -- NOT pinned onto it: seen in game 12/20/2026, a model pinned onto the hidden sledgehammer
    -- was hidden with it (an empty fist).
    if parent ~= target then
        if parent ~= nil then
            show(parent, true)
        end
        parent = target
        in_fist = false
        call("ENTITY::DETACH_ENTITY", "h,b,b->", prop, false, false)
        say("follow" .. (if held ~= nil then "hand" else "air"), "following the sledgehammer " .. (if held ~= nil then "in your hand" else "out in the world"))
    end
    if held and clock >= next_ready then
        next_ready = clock + 0.2
        vise.events.emit("thor:gripReady", { ready = true })
    end
    if projectile and (clock > projectile.deadline or not held) then projectile = nil end
    if projectile then
        if in_fist then
            call("ENTITY::DETACH_ENTITY", "h,b,b->", prop, false, false)
            in_fist = false
        end
        local p = projectile
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",prop,p.x,p.y,p.z,false,false,false,0.0)
        call("ENTITY::SET_ENTITY_ROTATION","h,v3,i32,b->",prop,p.spin,0.0,p.yaw,2,true)
    elseif held ~= nil then
        -- IN THE HAND: pinned to the hand's weapon bone (PH_R_Hand, bone 371 of the game
        -- skeleton), the bone the game holds a weapon by, with the grip correction. Where the
        -- game says a held weapon "is" was not where it is drawn (seen in game 12/20/2026: the
        -- hammer hung in the air behind the hand), so the hand itself is used.
        pin_t -= dt
        if whirl ~= nil then
            -- turned about the fist, every tick; the grip never leaves the hand
            in_fist = call("ENTITY::ATTACH_ENTITY_TO_ENTITY", ATTACH_SIG, prop, ped, HAND_BONE, 0.0, 0.0, 0.0, GRIP_X + (whirl :: number) % (math.pi * 2), 0.0, 0.0, false, false, false, false, 2)
        elseif not in_fist or pin_t <= 0 then
            pin_t = 0.5
            local ok_a, on = call("ENTITY::IS_ENTITY_ATTACHED_TO_ENTITY", "h,h->b", prop, ped)
            if not in_fist or not (ok_a and on == true) then
                local ok = call("ENTITY::ATTACH_ENTITY_TO_ENTITY", ATTACH_SIG, prop, ped, HAND_BONE, 0.0, 0.0, 0.0, GRIP_X, 0.0, 0.0, false, false, false, false, 2)
                in_fist = ok
                say("fist", "pinned to the weapon bone of your right hand (" .. tostring(ok) .. ")")
            end
        end
    else
        -- OUT OF THE HAND (thrown, flying back, lying there): put where the sledgehammer is,
        -- every tick, same place and same turn
        if in_fist then
            in_fist = false
            call("ENTITY::DETACH_ENTITY", "h,b,b->", prop, false, false)
        end
        local x, y, z = pos_of(target)
        local ok_r, rx, ry, rz = call("ENTITY::GET_ENTITY_ROTATION", "h,i32->v3", target, 2)
        if x ~= nil and ok_r and type(rx) == "number" and type(ry) == "number" and type(rz) == "number" then
            call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", prop, x :: number, y :: number, z :: number, false, false, false, 0.0)
            call("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", prop, rx, ry, rz, 2, true)
        else
            say("noread", "can't read where the sledgehammer is (" .. tostring(x) .. ", " .. tostring(rx) .. ")")
        end
    end
    show(prop, true)
    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", target, false) -- every tick: the game may show a weapon again
end)

vise.on_unload(function(_reason)
    all_off()
end)

vise.log("thor_hammer: ready (Astra's Mjolnir over the sledgehammer while you are Thor)")
