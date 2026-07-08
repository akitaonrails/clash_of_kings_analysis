----------------------------
-- Author: Elex
-- Date: 2017-08-11 Friday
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
local DragonInfoCell_New_ui = class("DragonInfoCell_New_ui")

--#ui propertys


--#function
function DragonInfoCell_New_ui:create(owner, viewType)
	local ret = DragonInfoCell_New_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("DragonInfoCell_New.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonInfoCell_New_ui:initLang()
	ButtonSmoker:setText(self.m_getBtn, "102153")
end

function DragonInfoCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonInfoCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonInfoCell_New_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return DragonInfoCell_New_ui

