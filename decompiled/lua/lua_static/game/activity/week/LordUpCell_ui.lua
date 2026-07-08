----------------------------
-- Author: Elex
-- Date: 2018-06-05 Tuesday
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
local LordUpCell_ui = class("LordUpCell_ui")

--#ui propertys


--#function
function LordUpCell_ui:create(owner, viewType)
	local ret = LordUpCell_ui.new()
	CustomUtility:LoadUi("LordUpgradePlanCell.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordUpCell_ui:initLang()
end

function LordUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordUpCell_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

return LordUpCell_ui

