----------------------------
-- Author: Elex
-- Date: 2019-07-30 Tuesday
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
local WorldBossAddUnders_ui = class("WorldBossAddUnders_ui")

--#ui propertys


--#function
function WorldBossAddUnders_ui:create(owner, viewType, paramTable)
	local ret = WorldBossAddUnders_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("WorldBossStateNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldBossAddUnders_ui:initLang()
end

function WorldBossAddUnders_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldBossAddUnders_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldBossAddUnders_ui

