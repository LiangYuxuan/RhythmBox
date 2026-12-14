local _, Engine = ...
local R = Engine.Core
---@class RhythmBoxNeighborhoodInitiative: AceAddon-3.0 & AceEvent-3.0
local NI = R:NewModule('NeighborhoodInitiative', 'AceEvent-3.0')

---@type RhythmBoxMiscModule
local M = R:GetModule('Misc')
M:Register(NI, "社区文化节提醒")

-- Lua functions
local _G = _G

-- WoW API / Variables
local C_NeighborhoodInitiative_GetNeighborhoodInitiativeInfo = C_NeighborhoodInitiative.GetNeighborhoodInitiativeInfo
local CreateFrame = CreateFrame

local HOUSING_DASHBOARD_NO_ACTIVE_INITIATIVE = HOUSING_DASHBOARD_NO_ACTIVE_INITIATIVE

function NI:NEIGHBORHOOD_INITIATIVE_UPDATED()
    local info = C_NeighborhoodInitiative_GetNeighborhoodInitiativeInfo()
    if (not info) or (info.isLoaded and info.initiativeID == 0) then
        self.window:Show()

        self:UnregisterEvent('NEIGHBORHOOD_INITIATIVE_UPDATED')
    end
end

function NI:BuildWindow()
    ---@class NeighborhoodInitiativeWindow: Frame & BackdropTemplate
    local window = CreateFrame('Frame', 'RhythmBoxNeighborhoodInitiativeWindow', _G.UIParent, 'BackdropTemplate')
    window:SetFrameStrata('DIALOG')
    window:SetPoint('TOP', _G.UIParent, 'TOP', 0, -200)
    window:SetSize(400, 100)
    R:SetupBackdrop(window, 'Transparent')
    self.window = window

    local closeButton = CreateFrame('Button', nil, window)
    closeButton:SetPoint('TOPRIGHT', -7, -7)
    closeButton:SetScript('OnClick', function()
        window:Hide()
    end)
    R:SetupCloseButton(closeButton)

    local text = window:CreateFontString(nil, 'ARTWORK')
    text:SetPoint('CENTER', window, 'CENTER', 0, 0)
    text:SetTextColor(1, 1, 1, 1)
    text:SetJustifyH('CENTER')
    R:SetupFont(text)
    text:SetText(HOUSING_DASHBOARD_NO_ACTIVE_INITIATIVE)
end

function NI:OnDisable()
    self.window:Hide()

    self:UnregisterAllEvents()
end

function NI:OnEnable()
    self.window:Hide()

    self:RegisterEvent('NEIGHBORHOOD_INITIATIVE_UPDATED')
end

function NI:OnInitialize()
    self:BuildWindow()
end
