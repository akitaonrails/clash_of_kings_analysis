----------------------------
-- Author: Elex
-- Date: 2021-04-12 Monday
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
local WorldCraftChooseTimeCell_ui = class("WorldCraftChooseTimeCell_ui")

--#ui propertys


--#function
function WorldCraftChooseTimeCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftChooseTimeCell_ui.new()
	CustomUtility:LoadUi("WorldCraftChooseTimeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftChooseTimeCell_ui:initLang()
end

function WorldCraftChooseTimeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftChooseTimeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftChooseTimeCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

return WorldCraftChooseTimeCell_ui

