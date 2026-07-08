----------------------------
-- Author: Elex
-- Date: 2025-09-25 Thursday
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
local TradeCaravanRewardCell_ui = class("TradeCaravanRewardCell_ui")

--#ui propertys


--#function
function TradeCaravanRewardCell_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanRewardCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TradeCaravanRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanRewardCell_ui:initLang()
end

function TradeCaravanRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TradeCaravanRewardCell_ui

