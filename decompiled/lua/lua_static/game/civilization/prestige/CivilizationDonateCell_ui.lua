----------------------------
-- Author: Elex
-- Date: 2018-03-29 Thursday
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
local CivilizationDonateCell_ui = class("CivilizationDonateCell_ui")

--#ui propertys


--#function
function CivilizationDonateCell_ui:create(owner, viewType)
	local ret = CivilizationDonateCell_ui.new()
	CustomUtility:LoadUi("CivilizationDonateCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationDonateCell_ui:initLang()
end

function CivilizationDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationDonateCell_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function CivilizationDonateCell_ui:onClickMoreBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreBtn", pSender, event)
end

function CivilizationDonateCell_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

return CivilizationDonateCell_ui

