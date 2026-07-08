----------------------------
-- Author: Elex
-- Date: 2025-10-22 Wednesday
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
local DBTWTroopInfoView_ui = class("DBTWTroopInfoView_ui")

--#ui propertys


--#function
function DBTWTroopInfoView_ui:create(owner, viewType, paramTable)
	local ret = DBTWTroopInfoView_ui.new()
	CustomUtility:LoadUi("DBTWTroopInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBTWTroopInfoView_ui:initLang()
end

function DBTWTroopInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTWTroopInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTWTroopInfoView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function DBTWTroopInfoView_ui:onCommandMarkClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCommandMarkClick", pSender, event)
end

return DBTWTroopInfoView_ui

