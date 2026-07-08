----------------------------
-- Author: Elex
-- Date: 2018-03-04 Sunday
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
local HeroGoodsCell_ui = class("HeroGoodsCell_ui")

--#ui propertys


--#function
function HeroGoodsCell_ui:create(owner, viewType)
	local ret = HeroGoodsCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("HeroGoodsCellForLua.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroGoodsCell_ui:initLang()
end

function HeroGoodsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGoodsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroGoodsCell_ui

