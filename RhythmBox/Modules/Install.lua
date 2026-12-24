local _, Engine = ...
local R = Engine.Core
---@class RhythmBoxInstall: AceAddon-3.0 & AceEvent-3.0 & AceHook-3.0
local I = R:NewModule('Install', 'AceEvent-3.0', 'AceHook-3.0')

-- Lua functions
local _G = _G
local ipairs, pairs = ipairs, pairs

-- WoW API / Variables
local ChangeChatColor = ChangeChatColor
local HideUIPanel = HideUIPanel
local JoinPermanentChannel = JoinPermanentChannel
local LoadBindings = LoadBindings
local SaveBindings = SaveBindings
local SetBinding = SetBinding

local FCF_OpenNewWindow = FCF_OpenNewWindow
local FCF_SetChatWindowFontSize = FCF_SetChatWindowFontSize
local FCFDock_SelectWindow = FCFDock_SelectWindow
local StaticPopup_Show = StaticPopup_Show
local ToggleChatColorNamesByClassGroup = ToggleChatColorNamesByClassGroup

local GROUPS = GROUPS
local GUILD = GUILD

local DEFAULT_BINDINGS = 0
local ACCOUNT_BINDINGS = 1

local unbindingMap = {
    'CTRL-F1',  -- SHAPESHIFTBUTTON1
    'CTRL-F2',  -- SHAPESHIFTBUTTON2
    'CTRL-F3',  -- SHAPESHIFTBUTTON3
    'CTRL-F4',  -- SHAPESHIFTBUTTON4
    'CTRL-F5',  -- SHAPESHIFTBUTTON5
    'CTRL-F6',  -- SHAPESHIFTBUTTON6
    'CTRL-F7',  -- SHAPESHIFTBUTTON7
    'CTRL-F8',  -- SHAPESHIFTBUTTON8
    'CTRL-F9',  -- SHAPESHIFTBUTTON9
    'CTRL-F10', -- SHAPESHIFTBUTTON10

    'SHIFT-F1', -- TARGETPET
    'SHIFT-F2', -- TARGETPARTYPET1
    'SHIFT-F3', -- TARGETPARTYPET2
    'SHIFT-F4', -- TARGETPARTYPET3
    'SHIFT-F5', -- TARGETPARTYPET4

    'F8',       -- TOGGLEBAG1
    'F9',       -- TOGGLEBAG2
    'F10',      -- TOGGLEBAG3
    'F11',      -- TOGGLEBAG4
    'F12',      -- TOGGLEBACKPACK
}

local bindingMap = {
    ['STRAFELEFT']              = 'A',
    ['STRAFERIGHT']             = 'D',

    ['MULTIACTIONBAR1BUTTON1']  = 'Q',
    ['MULTIACTIONBAR1BUTTON2']  = 'E',
    ['MULTIACTIONBAR1BUTTON3']  = 'R',
    ['MULTIACTIONBAR1BUTTON4']  = 'T',
    ['MULTIACTIONBAR1BUTTON5']  = 'F',
    ['MULTIACTIONBAR1BUTTON6']  = 'G',
    ['MULTIACTIONBAR1BUTTON7']  = 'SHIFT-Q',
    ['MULTIACTIONBAR1BUTTON8']  = 'SHIFT-E',
    ['MULTIACTIONBAR1BUTTON9']  = 'SHIFT-R',
    ['MULTIACTIONBAR1BUTTON10'] = 'SHIFT-T',
    ['MULTIACTIONBAR1BUTTON11'] = 'SHIFT-F',
    ['MULTIACTIONBAR1BUTTON12'] = 'SHIFT-G',

    ['MULTIACTIONBAR2BUTTON1']  = 'SHIFT-1',
    ['MULTIACTIONBAR2BUTTON2']  = 'SHIFT-2',
    ['MULTIACTIONBAR2BUTTON3']  = 'SHIFT-3',
    ['MULTIACTIONBAR2BUTTON4']  = 'SHIFT-4',
    ['MULTIACTIONBAR2BUTTON5']  = 'SHIFT-5',
    ['MULTIACTIONBAR2BUTTON6']  = 'SHIFT-6',
    ['MULTIACTIONBAR2BUTTON7']  = 'SHIFT-7',
    ['MULTIACTIONBAR2BUTTON8']  = 'SHIFT-8',
    ['MULTIACTIONBAR2BUTTON9']  = 'SHIFT-9',
    ['MULTIACTIONBAR2BUTTON10'] = 'SHIFT-0',
    ['MULTIACTIONBAR2BUTTON11'] = 'SHIFT--',
    ['MULTIACTIONBAR2BUTTON12'] = 'SHIFT-=',

    ['SHAPESHIFTBUTTON1']       = 'F1',
    ['SHAPESHIFTBUTTON2']       = 'F2',
    ['SHAPESHIFTBUTTON3']       = 'F3',
    ['SHAPESHIFTBUTTON4']       = 'F4',
    ['SHAPESHIFTBUTTON5']       = 'F5',
    ['SHAPESHIFTBUTTON6']       = 'F6',
    ['SHAPESHIFTBUTTON7']       = 'F7',
    ['SHAPESHIFTBUTTON8']       = 'F8',
    ['SHAPESHIFTBUTTON9']       = 'F9',
    ['SHAPESHIFTBUTTON10']      = 'F10',

    ['TOGGLEPINGLISTENER'] = 'BUTTON3',
    ['TOGGLEHOUSINGDASHBOARD'] = 'L',

    -- Rhythm Box
    ['CLICK RhythmBoxQMRandomMount:LeftButton'] = 'H',

    -- Narcissus
    ['CLICK Narci_Achievement_MinimapButton:LeftButton'] = 'Y',
    ['TOGGLEACHIEVEMENT'] = 'SHIFT-Y',
}

local allChatGroup = {
    -- Shared
    'SAY',
    'EMOTE',
    'YELL',
    'WHISPER',
    'PARTY',
    'PARTY_LEADER',
    'RAID',
    'RAID_LEADER',
    'RAID_WARNING',
    'INSTANCE_CHAT',
    'INSTANCE_CHAT_LEADER',
    'GUILD',
    'OFFICER',
    'GUILD_DISCORD',
    'MONSTER_SAY',
    'MONSTER_YELL',
    'MONSTER_EMOTE',
    'MONSTER_WHISPER',
    'MONSTER_BOSS_EMOTE',
    'MONSTER_BOSS_WHISPER',
    'ERRORS',
    'AFK',
    'DND',
    'IGNORED',
    'BG_HORDE',
    'BG_ALLIANCE',
    'BG_NEUTRAL',
    'COMBAT_XP_GAIN',
    'COMBAT_HONOR_GAIN',
    'COMBAT_FACTION_CHANGE',
    'SKILL',
    'LOOT',
    'MONEY',
    'CURRENCY',
    'OPENING',
    'TRADESKILLS',
    'PET_INFO',
    'COMBAT_MISC_INFO',
    'ACHIEVEMENT',
    'CHANNEL',
    'COMMUNITIES_CHANNEL',
    'TARGETICONS',
    'BN_WHISPER',
    'BN_INLINE_TOAST_ALERT',
    'PET_BATTLE_COMBAT_LOG',
    'PET_BATTLE_INFO',
    'VOICE_TEXT',

    -- Mainline
    'SYSTEM',
    'GUILD_ACHIEVEMENT',
    'PING',
}

local defaultChatGroup = {
    -- Shared
    'SAY',
    'EMOTE',
    'YELL',
    'WHISPER',
    'PARTY',
    'PARTY_LEADER',
    'RAID',
    'RAID_LEADER',
    'RAID_WARNING',
    'INSTANCE_CHAT',
    'INSTANCE_CHAT_LEADER',
    'GUILD',
    'OFFICER',
    'GUILD_DISCORD',
    'MONSTER_SAY',
    'MONSTER_YELL',
    'MONSTER_EMOTE',
    'MONSTER_WHISPER',
    'MONSTER_BOSS_EMOTE',
    'MONSTER_BOSS_WHISPER',
    'ERRORS',
    'AFK',
    'DND',
    'IGNORED',
    'BG_HORDE',
    'BG_ALLIANCE',
    'BG_NEUTRAL',
    'COMBAT_XP_GAIN',
    'COMBAT_HONOR_GAIN',
    'COMBAT_FACTION_CHANGE',
    'SKILL',
    'LOOT',
    'MONEY',
    'CURRENCY',
    -- 'OPENING',
    -- 'TRADESKILLS',
    -- 'PET_INFO',
    -- 'COMBAT_MISC_INFO',
    'ACHIEVEMENT',
    'CHANNEL',
    -- 'COMMUNITIES_CHANNEL',
    -- 'TARGETICONS',
    'BN_WHISPER',
    'BN_INLINE_TOAST_ALERT',
    -- 'PET_BATTLE_COMBAT_LOG',
    -- 'PET_BATTLE_INFO',
    -- 'VOICE_TEXT',

    -- Mainline
    'SYSTEM',
    'GUILD_ACHIEVEMENT',
    'PING',
}

local guildChatGroup = {
    'GUILD',
    'OFFICER',
    'GUILD_DISCORD',
    'GUILD_ACHIEVEMENT',
}

local partyChatGroup = {
    'PARTY',
    'PARTY_LEADER',
    'RAID',
    'RAID_LEADER',
    'RAID_WARNING',
    'INSTANCE_CHAT',
    'INSTANCE_CHAT_LEADER',
}

local whisperChatGroup = {
    'WHISPER',
    'BN_WHISPER',
}

---@diagnostic disable-next-line: unused-function
function I:FCF_ResetChatWindows()
    local frameGeneral = _G.ChatFrame1
    ---@type ChatFrame4
    local frameGuild = FCF_OpenNewWindow(GUILD)
    ---@type ChatFrame5
    local frameGroup = FCF_OpenNewWindow(GROUPS)
    ---@type ChatFrame6
    local framePM = FCF_OpenNewWindow("PM")

    for _, frame in ipairs(_G.CHAT_FRAMES --[[@as table<number, string>]]) do
        FCF_SetChatWindowFontSize(nil, _G[frame], 18)
    end

    frameGeneral:RemoveAllMessageGroups()
    for _, group in ipairs(defaultChatGroup) do
        frameGeneral:AddMessageGroup(group)
    end

    frameGuild:RemoveAllMessageGroups()
    for _, group in ipairs(guildChatGroup) do
        frameGuild:AddMessageGroup(group)
    end

    frameGroup:RemoveAllMessageGroups()
    for _, group in ipairs(partyChatGroup) do
        frameGroup:AddMessageGroup(group)
    end

    framePM:RemoveAllMessageGroups()
    for _, group in ipairs(whisperChatGroup) do
        framePM:AddMessageGroup(group)
    end

    JoinPermanentChannel('大脚世界频道', nil, 1)
    frameGeneral:AddChannel('大脚世界频道')

    for _, group in ipairs(allChatGroup) do
        ToggleChatColorNamesByClassGroup(true, group)
    end
    for i = 1, _G.MAX_WOW_CHAT_CHANNELS do
        ToggleChatColorNamesByClassGroup(true, 'CHANNEL' .. i)
    end

    ChangeChatColor('CHANNEL1', 0.76, 0.90, 0.91) -- General
    ChangeChatColor('CHANNEL2', 0.91, 0.62, 0.47) -- Trade
    ChangeChatColor('CHANNEL3', 0.91, 0.89, 0.47) -- Local Defense

    ---@diagnostic disable-next-line: undefined-field
    FCFDock_SelectWindow(_G.GENERAL_CHAT_DOCK, _G.ChatFrame1)

    R:Print("已完成聊天设置。")
end

function I:InstallKeyBinding()
    if _G.KeyBindingFrame then
        HideUIPanel(_G.KeyBindingFrame)
    end
    LoadBindings(DEFAULT_BINDINGS)

    for _, key in ipairs(unbindingMap) do
        SetBinding(key, nil)
    end
    for command, key in pairs(bindingMap) do
        SetBinding(key, command)
    end

    SaveBindings(ACCOUNT_BINDINGS)

    R:Print("已完成按键设置。")
end

function I:InstallChat()
    StaticPopup_Show('RESET_CHAT')
end

function I:InstallAll()
    self:InstallKeyBinding()
    self:InstallChat()
end

function I:OnDisable()
    self:UnhookAll()
end

function I:OnEnable()
    self:SecureHook('FCF_ResetChatWindows')
end
