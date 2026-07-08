----------------------------
-- Author: Elex
-- Date: 2019-11-04 Monday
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
local AllianceDuelPersonalRewardCell_ui = class("AllianceDuelPersonalRewardCell_ui")

--#ui propertys


--#function
function AllianceDuelPersonalRewardCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelPersonalRewardCell_ui.new()
	CustomUtility:LoadUi("AllianceDuelPersonalRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelPersonalRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "623910")
end

function AllianceDuelPersonalRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelPersonalRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceDuelPersonalRewardCell_ui

