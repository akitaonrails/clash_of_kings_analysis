----------------------------
-- Author: Elex
-- Date: 2019-06-13 Thursday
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
local FavorabilityDonateCell_ui = class("FavorabilityDonateCell_ui")

--#ui propertys


--#function
function FavorabilityDonateCell_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityDonateCell_ui.new()
	CustomUtility:LoadUi("FavorabilityDonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavorabilityDonateCell_ui:initLang()
end

function FavorabilityDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavorabilityDonateCell_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function FavorabilityDonateCell_ui:onClickMoreBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreBtn", pSender, event)
end

return FavorabilityDonateCell_ui

