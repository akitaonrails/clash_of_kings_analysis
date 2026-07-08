----------------------------
-- Author: Elex
-- Date: 2026-06-30 Tuesday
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
local AbyssWarShopCell_ui = class("AbyssWarShopCell_ui")

--#ui propertys


--#function
function AbyssWarShopCell_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarShopCell_ui:initLang()
end

function AbyssWarShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarShopCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return AbyssWarShopCell_ui

