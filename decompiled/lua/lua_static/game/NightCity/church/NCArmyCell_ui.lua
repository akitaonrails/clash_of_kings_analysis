----------------------------
-- Author: Elex
-- Date: 2021-07-06 Tuesday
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
local NCArmyCell_ui = class("NCArmyCell_ui")

--#ui propertys


--#function
function NCArmyCell_ui:create(owner, viewType, paramTable)
	local ret = NCArmyCell_ui.new()
	CustomUtility:LoadUi("NCArmyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCArmyCell_ui:initLang()
end

function NCArmyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCArmyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCArmyCell_ui:onClickArmy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArmy", pSender, event)
end

return NCArmyCell_ui

