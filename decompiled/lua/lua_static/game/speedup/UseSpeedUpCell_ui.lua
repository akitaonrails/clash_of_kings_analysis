----------------------------
-- Author: Elex
-- Date: 2019-06-20 Thursday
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
local UseSpeedUpCell_ui = class("UseSpeedUpCell_ui")

--#ui propertys


--#function
function UseSpeedUpCell_ui:create(owner, viewType, paramTable)
	local ret = UseSpeedUpCell_ui.new()
	CustomUtility:LoadUi("UseSpeedUpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function UseSpeedUpCell_ui:initLang()
end

function UseSpeedUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function UseSpeedUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function UseSpeedUpCell_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

return UseSpeedUpCell_ui

