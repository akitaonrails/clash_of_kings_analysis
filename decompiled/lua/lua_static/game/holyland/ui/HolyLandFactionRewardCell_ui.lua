----------------------------
-- Author: Elex
-- Date: 2025-08-25 Monday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local HolyLandFactionRewardCell_ui = class("HolyLandFactionRewardCell_ui")

--#ui propertys


--#function
function HolyLandFactionRewardCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFactionRewardCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandFactionRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFactionRewardCell_ui:initLang()
end

function HolyLandFactionRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFactionRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandFactionRewardCell_ui:onRequireGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRequireGetReward", pSender, event)
end

return HolyLandFactionRewardCell_ui

