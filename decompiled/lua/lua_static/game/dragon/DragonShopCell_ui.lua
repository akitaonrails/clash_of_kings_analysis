----------------------------
-- Author: Elex
-- Date: 2017-06-01 15:50:52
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
local DragonShopCell_ui = class("DragonShopCell_ui")

--#ui propertys


--#function
function DragonShopCell_ui:create(owner, viewType)
	local ret = DragonShopCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("DragonShopCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonShopCell_ui:initLang()
end

function DragonShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonShopCell_ui:onGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetClick", pSender, event)
end

return DragonShopCell_ui

