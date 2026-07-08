----------------------------
-- Author: Elex
-- Date: 2018-03-29 Thursday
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
local KingReturnDiscountCell_ui = class("KingReturnDiscountCell_ui")

--#ui propertys


--#function
function KingReturnDiscountCell_ui:create(owner, viewType)
	local ret = KingReturnDiscountCell_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("KingReturnDiscountCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnDiscountCell_ui:initLang()
end

function KingReturnDiscountCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnDiscountCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnDiscountCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function KingReturnDiscountCell_ui:onCheckButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCheckButtonClick", pSender, event)
end

return KingReturnDiscountCell_ui

