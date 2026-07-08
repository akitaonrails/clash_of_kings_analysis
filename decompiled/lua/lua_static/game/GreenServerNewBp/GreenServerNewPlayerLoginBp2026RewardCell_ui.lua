----------------------------
-- Author: Elex
-- Date: 2026-05-12 Tuesday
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
local GreenServerNewPlayerLoginBp2026RewardCell_ui = class("GreenServerNewPlayerLoginBp2026RewardCell_ui")

--#ui propertys


--#function
function GreenServerNewPlayerLoginBp2026RewardCell_ui:create(owner, viewType, paramTable)
	local ret = GreenServerNewPlayerLoginBp2026RewardCell_ui.new()
	CustomUtility:LoadUi("GreenServerNewPlayerLoginBp2026RewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenServerNewPlayerLoginBp2026RewardCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
end

function GreenServerNewPlayerLoginBp2026RewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerNewPlayerLoginBp2026RewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GreenServerNewPlayerLoginBp2026RewardCell_ui

