----------------------------
-- Author: Elex
-- Date: 2018-09-04 Tuesday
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
local MAFMainActivityCell_ui = class("MAFMainActivityCell_ui")

--#ui propertys


--#function
function MAFMainActivityCell_ui:create(owner, viewType, paramTable)
	local ret = MAFMainActivityCell_ui.new()
	CustomUtility:LoadUi("MAFMainActivityCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MAFMainActivityCell_ui:initLang()
end

function MAFMainActivityCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MAFMainActivityCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MAFMainActivityCell_ui:onClickActivityBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActivityBtn", pSender, event)
end

return MAFMainActivityCell_ui

