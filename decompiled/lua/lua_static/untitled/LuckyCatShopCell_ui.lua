----------------------------
-- Author: Elex
-- Date: 2025-07-03 Thursday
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
local LuckyCatShopCell_ui = class("LuckyCatShopCell_ui")

--#ui propertys


--#function
function LuckyCatShopCell_ui:create(owner, viewType, paramTable)
	local ret = LuckyCatShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("LuckyCatShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LuckyCatShopCell_ui:initLang()
end

function LuckyCatShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LuckyCatShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LuckyCatShopCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return LuckyCatShopCell_ui

