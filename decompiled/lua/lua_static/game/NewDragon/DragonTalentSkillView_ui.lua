----------------------------
-- Author: Elex
-- Date: 2018-05-24 Thursday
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
local DragonTalentSkillView_ui = class("DragonTalentSkillView_ui")

--#ui propertys


--#function
function DragonTalentSkillView_ui:create(owner, viewType)
	local ret = DragonTalentSkillView_ui.new()
	CustomUtility:LoadUi("DragonTalentSkillView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTalentSkillView_ui:initLang()
end

function DragonTalentSkillView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTalentSkillView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTalentSkillView_ui:onAddOneClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddOneClick", pSender, event)
end

function DragonTalentSkillView_ui:onMaxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMaxClick", pSender, event)
end

function DragonTalentSkillView_ui:onDetailBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDetailBtnClick", pSender, event)
end

return DragonTalentSkillView_ui

