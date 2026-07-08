----------------------------
-- Author: Elex
-- Date: 2019-06-12 Wednesday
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
local FavorabilityStoreCell_ui = class("FavorabilityStoreCell_ui")

--#ui propertys


--#function
function FavorabilityStoreCell_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityStoreCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("FavorabilityStoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavorabilityStoreCell_ui:initLang()
end

function FavorabilityStoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityStoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavorabilityStoreCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return FavorabilityStoreCell_ui

