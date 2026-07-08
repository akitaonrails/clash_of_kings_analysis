----------------------------
-- Author: Elex
-- Date: 2025-07-09 Wednesday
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
local BuyMoreGetMoreRewardCell_ui = class("BuyMoreGetMoreRewardCell_ui")

--#ui propertys


--#function
function BuyMoreGetMoreRewardCell_ui:create(owner, viewType, paramTable)
	local ret = BuyMoreGetMoreRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BuyMoreGetMoreRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuyMoreGetMoreRewardCell_ui:initLang()
end

function BuyMoreGetMoreRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuyMoreGetMoreRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuyMoreGetMoreRewardCell_ui:onClickCell(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCell", pSender, event)
end

return BuyMoreGetMoreRewardCell_ui

