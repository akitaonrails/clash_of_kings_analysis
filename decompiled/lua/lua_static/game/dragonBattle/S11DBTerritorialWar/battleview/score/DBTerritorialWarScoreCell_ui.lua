----------------------------
-- Author: Elex
-- Date: 2023-03-02 Thursday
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
local DBTerritorialWarScoreCell_ui = class("DBTerritorialWarScoreCell_ui")

--#ui propertys


--#function
function DBTerritorialWarScoreCell_ui:create(owner, viewType, paramTable)
	local ret = DBTerritorialWarScoreCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarScoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBTerritorialWarScoreCell_ui:initLang()
end

function DBTerritorialWarScoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTerritorialWarScoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTerritorialWarScoreCell_ui:onSwitchInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitchInfo", pSender, event)
end

return DBTerritorialWarScoreCell_ui

