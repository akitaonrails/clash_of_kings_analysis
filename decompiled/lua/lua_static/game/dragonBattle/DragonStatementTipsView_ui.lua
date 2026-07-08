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
local DragonStatementTipsView_ui = class("DragonStatementTipsView_ui")

--#ui propertys


--#function
function DragonStatementTipsView_ui:create(owner, viewType, paramTable)
	local ret = DragonStatementTipsView_ui.new()
	CustomUtility:LoadUi("DragonStatementTipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonStatementTipsView_ui:initLang()
end

function DragonStatementTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonStatementTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonStatementTipsView_ui:onBtnReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReturnClick", pSender, event)
end

function DragonStatementTipsView_ui:onBtnNoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnNoClick", pSender, event)
end

return DragonStatementTipsView_ui

