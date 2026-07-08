----------------------------
-- Author: Elex
-- Date: 2017-07-20 Thursday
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
local GoldGroupBuyConfirmDialogCell_ui = class("GoldGroupBuyConfirmDialogCell_ui")

--#ui propertys


--#function
function GoldGroupBuyConfirmDialogCell_ui:create(owner, viewType)
	local ret = GoldGroupBuyConfirmDialogCell_ui.new()
	CustomUtility:LoadUi("GoldGroupBuyConfirmDialogCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldGroupBuyConfirmDialogCell_ui:initLang()
end

function GoldGroupBuyConfirmDialogCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldGroupBuyConfirmDialogCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldGroupBuyConfirmDialogCell_ui:onSeletButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSeletButtonClick", pSender, event)
end

return GoldGroupBuyConfirmDialogCell_ui

