----------------------------
-- Author: Elex
-- Date: 2025-11-04 Tuesday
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
local HolyLandBPRewardCell_ui = class("HolyLandBPRewardCell_ui")

--#ui propertys


--#function
function HolyLandBPRewardCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBPRewardCell_ui.new()
	CustomUtility:LoadUi("HolyLandBPRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandBPRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
end

function HolyLandBPRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBPRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandBPRewardCell_ui

