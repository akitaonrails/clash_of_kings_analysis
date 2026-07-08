----------------------------
-- Author: Elex
-- Date: 2023-04-17 Monday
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
local PveBossStage_ui = class("PveBossStage_ui")

--#ui propertys


--#function
function PveBossStage_ui:create(owner, viewType, paramTable)
	local ret = PveBossStage_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PveBossStage.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveBossStage_ui:initLang()
end

function PveBossStage_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveBossStage_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PveBossStage_ui

