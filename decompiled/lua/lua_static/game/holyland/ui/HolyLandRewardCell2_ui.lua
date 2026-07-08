----------------------------
-- Author: Elex
-- Date: 2025-06-12 Thursday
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
local HolyLandRewardCell2_ui = class("HolyLandRewardCell2_ui")

--#ui propertys


--#function
function HolyLandRewardCell2_ui:create(owner, viewType, paramTable)
	local ret = HolyLandRewardCell2_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandRewardCell2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandRewardCell2_ui:initLang()
end

function HolyLandRewardCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandRewardCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandRewardCell2_ui

