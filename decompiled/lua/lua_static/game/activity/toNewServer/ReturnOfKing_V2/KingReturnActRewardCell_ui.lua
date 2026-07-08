----------------------------
-- Author: Elex
-- Date: 2019-04-19 Friday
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
local KingReturnActRewardCell_ui = class("KingReturnActRewardCell_ui")

--#ui propertys


--#function
function KingReturnActRewardCell_ui:create(owner, viewType, paramTable)
	local ret = KingReturnActRewardCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("KingReturnActRewardCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnActRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_tips2Label, "115018")
end

function KingReturnActRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnActRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingReturnActRewardCell_ui

