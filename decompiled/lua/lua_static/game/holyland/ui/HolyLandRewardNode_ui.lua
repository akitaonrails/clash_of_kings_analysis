----------------------------
-- Author: Elex
-- Date: 2025-09-01 Monday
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
local HolyLandRewardNode_ui = class("HolyLandRewardNode_ui")

--#ui propertys


--#function
function HolyLandRewardNode_ui:create(owner, viewType, paramTable)
	local ret = HolyLandRewardNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandRewardNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandRewardNode_ui:initLang()
end

function HolyLandRewardNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandRewardNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandRewardNode_ui:onControlButton33(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton33", pSender, event)
end

return HolyLandRewardNode_ui

