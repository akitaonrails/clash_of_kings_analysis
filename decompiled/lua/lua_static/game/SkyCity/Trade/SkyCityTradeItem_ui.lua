----------------------------
-- Author: Elex
-- Date: 2024-06-24 Monday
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
local SkyCityTradeItem_ui = class("SkyCityTradeItem_ui")

--#ui propertys


--#function
function SkyCityTradeItem_ui:create(owner, viewType, paramTable)
	local ret = SkyCityTradeItem_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityTradeItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityTradeItem_ui:initLang()
end

function SkyCityTradeItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityTradeItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityTradeItem_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

return SkyCityTradeItem_ui

