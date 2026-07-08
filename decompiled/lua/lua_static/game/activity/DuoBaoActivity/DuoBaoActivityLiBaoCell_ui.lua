----------------------------
-- Author: Elex
-- Date: 2019-01-11 Friday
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
local DuoBaoActivityLiBaoCell_ui = class("DuoBaoActivityLiBaoCell_ui")

--#ui propertys


--#function
function DuoBaoActivityLiBaoCell_ui:create(owner, viewType, paramTable)
	local ret = DuoBaoActivityLiBaoCell_ui.new()
	CustomUtility:LoadUi("DuoBaoActivityLiBaoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DuoBaoActivityLiBaoCell_ui:initLang()
end

function DuoBaoActivityLiBaoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DuoBaoActivityLiBaoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DuoBaoActivityLiBaoCell_ui:onBoxButtonClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButtonClick1", pSender, event)
end

function DuoBaoActivityLiBaoCell_ui:onBoxButtonClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButtonClick2", pSender, event)
end

function DuoBaoActivityLiBaoCell_ui:onBoxButtonClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButtonClick3", pSender, event)
end

return DuoBaoActivityLiBaoCell_ui

