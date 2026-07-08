----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local FlopGiftLibaoCell_ui = class("FlopGiftLibaoCell_ui")

--#ui propertys


--#function
function FlopGiftLibaoCell_ui:create(owner, viewType, paramTable)
	local ret = FlopGiftLibaoCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FlopGiftLibaoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlopGiftLibaoCell_ui:initLang()
end

function FlopGiftLibaoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopGiftLibaoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlopGiftLibaoCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return FlopGiftLibaoCell_ui

