----------------------------
-- Author: Elex
-- Date: 2019-08-22 Thursday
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
local SoldierRankCell_ui = class("SoldierRankCell_ui")

--#ui propertys


--#function
function SoldierRankCell_ui:create(owner, viewType, paramTable)
	local ret = SoldierRankCell_ui.new()
	CustomUtility:LoadUi("SoldierRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoldierRankCell_ui:initLang()
end

function SoldierRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierRankCell_ui:onClickShow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShow", pSender, event)
end

return SoldierRankCell_ui

