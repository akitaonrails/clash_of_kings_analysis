----------------------------
-- Author: Elex
-- Date: 2017-04-20 14:35:32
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
local NeutralShopLineCell_ui = class("NeutralShopLineCell_ui")

--#ui propertys


--#function
function NeutralShopLineCell_ui:create(owner, viewType)
	local ret = NeutralShopLineCell_ui.new()
	CustomUtility:LoadUi("NeutralShopLineCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeutralShopLineCell_ui:initLang()
end

function NeutralShopLineCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeutralShopLineCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NeutralShopLineCell_ui

