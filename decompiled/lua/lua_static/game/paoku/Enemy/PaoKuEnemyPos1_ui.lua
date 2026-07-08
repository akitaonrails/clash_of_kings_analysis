----------------------------
-- Author: Elex
-- Date: 2025-12-22 Monday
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
local PaoKuEnemyPos1_ui = class("PaoKuEnemyPos1_ui")

--#ui propertys


--#function
function PaoKuEnemyPos1_ui:create(owner, viewType, paramTable)
	local ret = PaoKuEnemyPos1_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PaoKuEnemyPos1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuEnemyPos1_ui:initLang()
end

function PaoKuEnemyPos1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuEnemyPos1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PaoKuEnemyPos1_ui

