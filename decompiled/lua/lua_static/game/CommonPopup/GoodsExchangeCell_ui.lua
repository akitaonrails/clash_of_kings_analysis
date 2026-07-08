----------------------------
-- Author: Elex
-- Date: 2021-07-15 Thursday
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
local GoodsExchangeCell_ui = class("GoodsExchangeCell_ui")

--#ui propertys


--#function
function GoodsExchangeCell_ui:create(owner, viewType, paramTable)
	local ret = GoodsExchangeCell_ui.new()
	CustomUtility:LoadUi("GoodsExchangeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoodsExchangeCell_ui:initLang()
end

function GoodsExchangeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoodsExchangeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GoodsExchangeCell_ui

