----------------------------
-- Author: Elex
-- Date: 2025-10-30 Thursday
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
local DragonListNewCell_ui = class("DragonListNewCell_ui")

--#ui propertys


--#function
function DragonListNewCell_ui:create(owner, viewType, paramTable)
	local ret = DragonListNewCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonListCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonListNewCell_ui:initLang()
end

function DragonListNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonListNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonListNewCell_ui:onClickGet_1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_1", pSender, event)
end

function DragonListNewCell_ui:onClickGet_2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_2", pSender, event)
end

function DragonListNewCell_ui:onClickGet_3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_3", pSender, event)
end

function DragonListNewCell_ui:onClickGet_4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_4", pSender, event)
end

return DragonListNewCell_ui

