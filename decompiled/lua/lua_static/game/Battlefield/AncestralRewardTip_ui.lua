----------------------------
-- Author: Elex
-- Date: 2021-03-26 Friday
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
local AncestralRewardTip_ui = class("AncestralRewardTip_ui")

--#ui propertys


--#function
function AncestralRewardTip_ui:create(owner, viewType, paramTable)
	local ret = AncestralRewardTip_ui.new()
	CustomUtility:LoadUi("AncestralRewardTip.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralRewardTip_ui:initLang()
end

function AncestralRewardTip_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralRewardTip_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralRewardTip_ui

