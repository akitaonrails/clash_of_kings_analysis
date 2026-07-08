----------------------------
-- Author: Elex
-- Date: 2022-03-01 Tuesday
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
local CityStyleProcess_ui = class("CityStyleProcess_ui")

--#ui propertys


--#function
function CityStyleProcess_ui:create(owner, viewType, paramTable)
	local ret = CityStyleProcess_ui.new()
	CustomUtility:LoadUi("CityStyleProcess.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CityStyleProcess_ui:initLang()
	LabelSmoker:setText(self.m_text, "683828")
end

function CityStyleProcess_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CityStyleProcess_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CityStyleProcess_ui

