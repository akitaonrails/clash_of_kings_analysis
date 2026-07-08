----------------------------
-- Author: Elex
-- Date: 2023-04-18 Tuesday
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
local AtlantisBossRaidSkillIcon_ui = class("AtlantisBossRaidSkillIcon_ui")

--#ui propertys


--#function
function AtlantisBossRaidSkillIcon_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidSkillIcon_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidSkillIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidSkillIcon_ui:initLang()
end

function AtlantisBossRaidSkillIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidSkillIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AtlantisBossRaidSkillIcon_ui

