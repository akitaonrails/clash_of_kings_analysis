----------------------------
-- Author: Elex
-- Date: 2023-08-10 Thursday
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
local AncestorsBlessingRewardPreCell_ui = class("AncestorsBlessingRewardPreCell_ui")

--#ui propertys


--#function
function AncestorsBlessingRewardPreCell_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingRewardPreCell_ui.new()
	CustomUtility:LoadUi("AncestorsBlessingRewardPreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestorsBlessingRewardPreCell_ui:initLang()
	ButtonSmoker:setText(self.m_buyBtn, "111908")
end

function AncestorsBlessingRewardPreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingRewardPreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestorsBlessingRewardPreCell_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

return AncestorsBlessingRewardPreCell_ui

