----------------------------
-- Author: Elex
-- Date: 2026-01-06 Tuesday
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
local OverviewSubCell_ui = class("OverviewSubCell_ui")

--#ui propertys


--#function
function OverviewSubCell_ui:create(owner, viewType, paramTable)
	local ret = OverviewSubCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OverviewSubCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OverviewSubCell_ui:initLang()
end

function OverviewSubCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OverviewSubCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OverviewSubCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return OverviewSubCell_ui

