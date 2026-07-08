----------------------------
-- Author: Elex
-- Date: 2019-03-08 Friday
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
local CivilizationUseItemStatusCell_ui = class("CivilizationUseItemStatusCell_ui")

--#ui propertys


--#function
function CivilizationUseItemStatusCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizationUseItemStatusCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("CivilizationUseItemStatusCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationUseItemStatusCell_ui:initLang()
end

function CivilizationUseItemStatusCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationUseItemStatusCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationUseItemStatusCell_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function CivilizationUseItemStatusCell_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function CivilizationUseItemStatusCell_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

return CivilizationUseItemStatusCell_ui

