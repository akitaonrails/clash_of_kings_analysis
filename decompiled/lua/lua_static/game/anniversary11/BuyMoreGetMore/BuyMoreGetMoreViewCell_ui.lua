----------------------------
-- Author: Elex
-- Date: 2026-06-25 Thursday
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
local BuyMoreGetMoreViewCell_ui = class("BuyMoreGetMoreViewCell_ui")

--#ui propertys


--#function
function BuyMoreGetMoreViewCell_ui:create(owner, viewType, paramTable)
	local ret = BuyMoreGetMoreViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BuyMoreGetMoreViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuyMoreGetMoreViewCell_ui:initLang()
end

function BuyMoreGetMoreViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuyMoreGetMoreViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuyMoreGetMoreViewCell_ui:onBtnRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRewardClick", pSender, event)
end

return BuyMoreGetMoreViewCell_ui

