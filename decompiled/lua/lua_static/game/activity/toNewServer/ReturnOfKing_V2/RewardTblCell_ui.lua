----------------------------
-- Author: Elex
-- Date: 2018-11-26 Monday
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
local RewardTblCell_ui = class("RewardTblCell_ui")

--#ui propertys


--#function
function RewardTblCell_ui:create(owner, viewType, paramTable)
	local ret = RewardTblCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("KingReturnRewardTblCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RewardTblCell_ui:initLang()
	LabelSmoker:setText(self.m_tips2Label, "115018")
end

function RewardTblCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RewardTblCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RewardTblCell_ui

