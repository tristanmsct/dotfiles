--                        _ _
--  _ __ ___   ___  _ __ (_) |_ ___  _ __
-- | '_ ` _ \ / _ \| '_ \| | __/ _ \| '__|
-- | | | | | | (_) | | | | | || (_) | |
-- |_| |_| |_|\___/|_| |_|_|\__\___/|_|
--
-- ----------------------------------------------------------------------------------------------------------------------------------------

-- --------------------------------------------------------------------------------------
-- Base setup
-- --------------------------------------------------------------------------------------
local monitor_utils = require("scripts.monitor-utils")
local smw = require("plugins.split-monitor-workspaces")
local state = require("scripts.state-utils")

-- Base split_monitor_workspaces plugin configuration.
smw.setup({
    keep_focused                 = true,
    enable_notifications         = false,
    enable_persistent_workspaces = true,
    enable_wrapping              = true,
    link_monitors                = false
})

-- --------------------------------------------------------------------------------------
-- Helper functions
-- --------------------------------------------------------------------------------------
local function set_integrated_monitor()
    local s = monitor_utils.MONITOR_CATALOG.internal
    hl.monitor({
        output              = s.name,
        disabled            = false,
        mode                = s.mode,
        position            = s.position,
        scale               = s.scale,
        bitdepth            = s.bitdepth,
        supports_wide_color = -1,
    })
end

local function setup_monitors(layout_mode)
    local external_only = layout_mode == "external_only"
    local mirror        = layout_mode == "mirror"
    local priority, max_workspaces = {}, {}

    if external_only then
        hl.monitor({ output = "eDP-1", disabled = true })
    else
        set_integrated_monitor()
        table.insert(priority, "eDP-1")
        max_workspaces["eDP-1"] = 3
    end

    for _, mon in ipairs(hl.get_monitors({ all = true })) do
        if mon.name ~= "eDP-1" then
            if mirror then
                hl.monitor({ output = mon.name, mirror = "eDP-1" })
            else
                local s = monitor_utils.settings_for(mon)
                local opts = {
                    output              = mon.name,
                    mode                = s.mode,
                    scale               = s.scale,
                    position            = external_only and "auto" or s.position,
                    supports_wide_color = -1,
                }
                table.insert(priority, mon.name)
                max_workspaces[mon.name] = 3
                hl.monitor(opts)
            end
        end
    end

    if #priority == 1 then
        max_workspaces[priority[1]] = 4
    end

    smw.setup({ monitor_priority = priority, max_workspaces = max_workspaces })
end

local function setup_workspaces(layout_mode)
    if layout_mode == "fallback" then
        set_integrated_monitor()
        state.set("monitor", "layout_preference", "extend")
    else
        setup_monitors(layout_mode)
    end
end

local function current_layout_mode()
    local active = hl.get_monitors()
    local all = hl.get_monitors({ all = true })
    local topology = monitor_utils.detect_topology(active, all)
    local layout_preference = state.get("monitor", "layout_preference") or "auto"
    return monitor_utils.resolve_layout_mode(topology, layout_preference)
end

local function persist_setup_id()
    local monitors = hl.get_monitors({ all = true })
    state.set("monitor", "setup_id", monitor_utils.detect_setup_id(monitors))
end

local function apply_layout_mode(layout_mode)
    state.set("monitor", "layout_mode", layout_mode)
    setup_workspaces(layout_mode)
end

-- --------------------------------------------------------------------------------------
-- Monitor setup
-- --------------------------------------------------------------------------------------
local previous_layout_mode = state.get("monitor", "layout_mode")
local layout_mode = current_layout_mode()
persist_setup_id()
if layout_mode ~= previous_layout_mode then state.set("monitor", "settle", true) end
apply_layout_mode(layout_mode)

hl.on("monitor.layout_changed", function()
    persist_setup_id()
    local layout_mode = current_layout_mode()
    if layout_mode ~= state.get("monitor", "layout_mode") then
        apply_layout_mode(layout_mode)
        hl.dispatch(hl.dsp.exec_cmd("hyprctl reload"))
    elseif state.get("monitor", "settle") then
        state.set("monitor", "settle", nil)
        hl.dispatch(hl.dsp.exec_cmd("hyprctl reload"))
    end
    hl.dispatch(hl.dsp.exec_cmd(os.getenv("XDG_CONFIG_HOME") .. "/wallust/scripts/change-hyprlock-target"))
end)

-- So new monitor get the new wallpaper. No need to do it on remove.
hl.on("monitor.added", function()
    persist_setup_id()
    hl.dispatch(hl.dsp.exec_cmd("waypaper --restore"))
end)
