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
local LordUpTabCell_ui = class("LordUpTabCell_ui")

--#ui propertys


--#function
function LordUpTabCell_ui:create(owner, viewType)
	local ret = LordUpTabCell_ui.new()
	CustomUtility:LoadUi("LordUpgradeTabCell.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordUpTabCell_ui:initLang()
end

function LordUpTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordUpTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordUpTabCell_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

return LordUpTabCell_ui

