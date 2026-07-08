----------------------------
-- Author: Elex
-- Date: 2017-04-24 21:22:30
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
local NeutralShopCell_ui = class("NeutralShopCell_ui")

--#ui propertys


--#function
function NeutralShopCell_ui:create(owner, viewType)
	local ret = NeutralShopCell_ui.new()
	CustomUtility:LoadUi("NeutralShopCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeutralShopCell_ui:initLang()
end

function NeutralShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeutralShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NeutralShopCell_ui:onGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetClick", pSender, event)
end

return NeutralShopCell_ui

