----------------------------
-- Author: Elex
-- Date: 2020-06-19 Friday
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
local WorldCraftQuizInfoCell_ui = class("WorldCraftQuizInfoCell_ui")

--#ui propertys


--#function
function WorldCraftQuizInfoCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftQuizInfoCell_ui.new()
	CustomUtility:LoadUi("WorldCraftQuizInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftQuizInfoCell_ui:initLang()
	ButtonSmoker:setText(self.m_betBtn, "45000737")
end

function WorldCraftQuizInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftQuizInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftQuizInfoCell_ui:onClickBetButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBetButton", pSender, event)
end

return WorldCraftQuizInfoCell_ui

