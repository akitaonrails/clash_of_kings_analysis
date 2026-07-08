----------------------------
-- Author: Elex
-- Date: 2024-07-18 Thursday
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
local SBFArmsShopCell_ui = class("SBFArmsShopCell_ui")

--#ui propertys


--#function
function SBFArmsShopCell_ui:create(owner, viewType, paramTable)
	local ret = SBFArmsShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFArmsShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFArmsShopCell_ui:initLang()
end

function SBFArmsShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFArmsShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFArmsShopCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return SBFArmsShopCell_ui

