----------------------------
-- Author: Elex
-- Date: 2024-04-19 Friday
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
local AlchemyWorkShopIllustratedCell_ui = class("AlchemyWorkShopIllustratedCell_ui")

--#ui propertys


--#function
function AlchemyWorkShopIllustratedCell_ui:create(owner, viewType, paramTable)
	local ret = AlchemyWorkShopIllustratedCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AlchemyWorkShopIllustratedCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyWorkShopIllustratedCell_ui:initLang()
end

function AlchemyWorkShopIllustratedCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyWorkShopIllustratedCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AlchemyWorkShopIllustratedCell_ui

