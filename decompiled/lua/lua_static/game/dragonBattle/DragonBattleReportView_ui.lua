----------------------------
-- Author: Elex
-- Date: 2017-12-21 21:21:53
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
local DragonBattleReportView_ui = class("DragonBattleReportView_ui")

--#ui propertys


--#function
function DragonBattleReportView_ui:create(owner, viewType)
	local ret = DragonBattleReportView_ui.new()
	CustomUtility:LoadUi("DragonBattleReportView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleReportView_ui:initLang()
end

function DragonBattleReportView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleReportView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleReportView_ui

