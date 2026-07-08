----------------------------
-- Author: Elex
-- Date: 2020-04-02 Thursday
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
local CivilizationShopCell_ui = class("CivilizationShopCell_ui")

--#ui propertys


--#function
function CivilizationShopCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizationShopCell_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("CivilizationShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationShopCell_ui:initLang()
end

function CivilizationShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationShopCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return CivilizationShopCell_ui

