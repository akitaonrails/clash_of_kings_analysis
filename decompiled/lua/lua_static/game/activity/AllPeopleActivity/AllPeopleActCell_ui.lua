----------------------------
-- Author: Elex
-- Date: 2020-09-27 Sunday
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
local AllPeopleActCell_ui = class("AllPeopleActCell_ui")

--#ui propertys


--#function
function AllPeopleActCell_ui:create(owner, viewType, paramTable)
	local ret = AllPeopleActCell_ui.new()
	CustomUtility:LoadUi("AllPeopleActCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllPeopleActCell_ui:initLang()
end

function AllPeopleActCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllPeopleActCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllPeopleActCell_ui:onControlButton11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton11", pSender, event)
end

function AllPeopleActCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return AllPeopleActCell_ui

