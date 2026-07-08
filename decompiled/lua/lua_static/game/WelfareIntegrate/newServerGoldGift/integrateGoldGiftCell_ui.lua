----------------------------
-- Author: Elex
-- Date: 2019-09-26 Thursday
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
local integrateGoldGiftCell_ui = class("integrateGoldGiftCell_ui")

--#ui propertys


--#function
function integrateGoldGiftCell_ui:create(owner, viewType, paramTable)
	local ret = integrateGoldGiftCell_ui.new()
	CustomUtility:LoadUi("integrateGoldGiftCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateGoldGiftCell_ui:initLang()
end

function integrateGoldGiftCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateGoldGiftCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return integrateGoldGiftCell_ui

