_addon.name = 'Kupoof'
_addon.author = 'Linktri @ Asura'
_addon.version = '1.0.0'
_addon.commands = {'kupoof'}

-- Magian trial done -> stop Silmaril -> //warp home. Kupo... poof!

---------------------------------------------------------------- settings
local STOP_COMMAND = 'sm stop'  -- 'sm stop all' stops every character
local WARP_INPUT   = '//warp'   -- sent exactly as if typed (MyHome2)
local START_DELAY  = 4          -- seconds for the last action to finish
local ENGAGED_WAIT = 15         -- seconds to wait for combat to end
local RETRY_DELAY  = 40         -- seconds before trying the warp again
local MAX_TRIES    = 3
local GIVE_UP      = 300        -- seconds to wait while dead, in a menu, etc.
------------------------------------------------------------------------

local TRIAL_COMPLETE = 584      -- "You have completed Trial X."

local armed = true
local running = false
local run_id = 0                -- changing this cancels any pending steps

local function say(text)
    windower.add_to_chat(207, 'Kupoof: ' .. text)
end

local function cancel()
    run_id = run_id + 1
    running = false
end

local function try_warp(id, tries, waited)
    if id ~= run_id then return end

    local player = windower.ffxi.get_player()
    local status = player and player.status
    -- 0 = idle, 1 = engaged; anything else (dead, resting, menu) can't warp
    local ready = status == 0 or (status == 1 and waited >= ENGAGED_WAIT)

    if not ready then
        if waited >= GIVE_UP then
            cancel()
            say('Could not warp (busy too long). Silmaril is stopped.')
            return
        end
        coroutine.schedule(function() try_warp(id, tries, waited + 1) end, 1)
        return
    end

    if tries >= MAX_TRIES then
        cancel()
        say('Still here after ' .. MAX_TRIES .. ' warp tries. Giving up.')
        return
    end

    windower.send_command(STOP_COMMAND) -- harmless repeat, in case it was restarted
    say('Warping home (try ' .. (tries + 1) .. ' of ' .. MAX_TRIES .. ').')
    windower.chat.input(WARP_INPUT)
    coroutine.schedule(function() try_warp(id, tries + 1, 0) end, RETRY_DELAY)
end

local function trial_complete(trial)
    if not armed or running then return end
    running = true
    run_id = run_id + 1
    local id = run_id

    windower.send_command(STOP_COMMAND)
    say('Trial ' .. tostring(trial) .. ' complete, kupo! Silmaril stopped. //kupoof cancel to stay.')
    coroutine.schedule(function() try_warp(id, 0, 0) end, START_DELAY)
end

-- Chat log. The line must START with the message, so another player
-- saying it (which always has their name in front) can't set this off.
windower.register_event('incoming text', function(original)
    if not armed or running or not original:find('completed Trial', 1, true) then return end
    local line = original:gsub('[\30\31].', ''):gsub('^[%c%s]+', '')
    local trial = line:match('^You have completed Trial (%d+)')
    if trial then trial_complete(trial) end
end)

-- Backup: the game's own message, in case a chat filter hides the line.
windower.register_event('action message', function(actor_id, target_id, _, _, message_id, param_1)
    if message_id ~= TRIAL_COMPLETE then return end
    local player = windower.ffxi.get_player()
    if player and (actor_id == player.id or target_id == player.id) then
        trial_complete(param_1)
    end
end)

-- 0x00B = leaving the zone, so the warp worked (even within the same zone).
windower.register_event('incoming chunk', function(id)
    if id == 0x00B and running then cancel() end
end)

windower.register_event('logout', cancel)

windower.register_event('addon command', function(command)
    command = command and command:lower() or 'status'
    if command == 'on' then
        armed = true
        say('On. Watching for a finished trial.')
    elseif command == 'off' then
        armed = false
        cancel()
        say('Off.')
    elseif command == 'cancel' then
        say(running and 'Warp canceled. Silmaril is still stopped.' or 'Nothing to cancel.')
        cancel()
    elseif command == 'test' then
        if not armed then
            say('Turn it on first: //kupoof on')
        else
            trial_complete('TEST')
        end
    elseif command == 'status' then
        say(running and 'Warping home.' or armed and 'On. Watching for a finished trial.' or 'Off.')
    else
        say('Commands: on, off, cancel, test, status')
    end
end)
