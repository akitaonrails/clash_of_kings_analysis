----------------------------
-- Author: Elex
-- Date: 2018-06-15 Friday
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
local DragonStatementView_ui = class("DragonStatementView_ui")

--#ui propertys


--#function
function DragonStatementView_ui:create(owner, viewType, paramTable)
	local ret = DragonStatementView_ui.new()
	CustomUtility:LoadUi("DragonStatementView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonStatementView_ui:initLang()
end

function DragonStatementView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonStatementView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonStatementView_ui:onBtnYesClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnYesClick", pSender, event)
end

function DragonStatementView_ui:onBtnNoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnNoClick", pSender, event)
end

return DragonStatementView_ui

