----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local PVEBuyItemCell_ui = class("PVEBuyItemCell_ui")

--#ui propertys


--#function
function PVEBuyItemCell_ui:create(owner, viewType, paramTable)
	local ret = PVEBuyItemCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PVEBuyItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuyItemCell_ui:initLang()
end

function PVEBuyItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuyItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuyItemCell_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return PVEBuyItemCell_ui

