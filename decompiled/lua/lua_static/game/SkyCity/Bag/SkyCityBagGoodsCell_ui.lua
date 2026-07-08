----------------------------
-- Author: Elex
-- Date: 2024-03-26 Tuesday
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
local SkyCityBagGoodsCell_ui = class("SkyCityBagGoodsCell_ui")

--#ui propertys


--#function
function SkyCityBagGoodsCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCityBagGoodsCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityBagGoodsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityBagGoodsCell_ui:initLang()
end

function SkyCityBagGoodsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityBagGoodsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityBagGoodsCell_ui:onClickUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtnClick", pSender, event)
end

function SkyCityBagGoodsCell_ui:onClickInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfoBtnClick", pSender, event)
end

return SkyCityBagGoodsCell_ui

