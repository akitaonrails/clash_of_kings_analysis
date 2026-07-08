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
local SoldierRankPointCell_ui = class("SoldierRankPointCell_ui")

--#ui propertys


--#function
function SoldierRankPointCell_ui:create(owner, viewType, paramTable)
	local ret = SoldierRankPointCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("SoldierRankPointCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoldierRankPointCell_ui:initLang()
end

function SoldierRankPointCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierRankPointCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierRankPointCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return SoldierRankPointCell_ui

