----------------------------
-- Author: Elex
-- Date: 2021-03-16 Tuesday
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
local PveLevelDetailInfoCell_ui = class("PveLevelDetailInfoCell_ui")

--#ui propertys


--#function
function PveLevelDetailInfoCell_ui:create(owner, viewType, paramTable)
	local ret = PveLevelDetailInfoCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("PveLevelDetailInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveLevelDetailInfoCell_ui:initLang()
end

function PveLevelDetailInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveLevelDetailInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveLevelDetailInfoCell_ui:onClickSoldierConfig(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSoldierConfig", pSender, event)
end

return PveLevelDetailInfoCell_ui

