----------------------------
-- Author: Elex
-- Date: 2019-03-07 Thursday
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
local FesActInviteNewPlayerMissionTipsCell_ui = class("FesActInviteNewPlayerMissionTipsCell_ui")

--#ui propertys


--#function
function FesActInviteNewPlayerMissionTipsCell_ui:create(owner, viewType, paramTable)
	local ret = FesActInviteNewPlayerMissionTipsCell_ui.new()
	CustomUtility:LoadUi("FesActInviteNewPlayerMissionTipsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FesActInviteNewPlayerMissionTipsCell_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9700359")
end

function FesActInviteNewPlayerMissionTipsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FesActInviteNewPlayerMissionTipsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FesActInviteNewPlayerMissionTipsCell_ui

