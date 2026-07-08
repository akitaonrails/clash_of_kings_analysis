----------------------------
-- Author: Elex
-- Date: 2023-05-17 Wednesday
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
local AtlantisBossRaidSkillDes_ui = class("AtlantisBossRaidSkillDes_ui")

--#ui propertys


--#function
function AtlantisBossRaidSkillDes_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidSkillDes_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidSkillDes.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidSkillDes_ui:initLang()
end

function AtlantisBossRaidSkillDes_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidSkillDes_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidSkillDes_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return AtlantisBossRaidSkillDes_ui

