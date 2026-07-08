----------------------------
-- Author: Elex
-- Date: 2022-04-29 Friday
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
local SeaWarBossAddUnders_ui = class("SeaWarBossAddUnders_ui")

--#ui propertys


--#function
function SeaWarBossAddUnders_ui:create(owner, viewType, paramTable)
	local ret = SeaWarBossAddUnders_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("SeaWarBossStateNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarBossAddUnders_ui:initLang()
end

function SeaWarBossAddUnders_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarBossAddUnders_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarBossAddUnders_ui

