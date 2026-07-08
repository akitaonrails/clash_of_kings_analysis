----------------------------
-- Author: Elex
-- Date: 2018-09-10 Monday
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
local MAFHeavenlyDogView_ui = class("MAFHeavenlyDogView_ui")

--#ui propertys


--#function
function MAFHeavenlyDogView_ui:create(owner, viewType, paramTable)
	local ret = MAFHeavenlyDogView_ui.new()
	CustomUtility:LoadUi("MAFHeavenlyDogView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MAFHeavenlyDogView_ui:initLang()
	ButtonSmoker:setText(self.m_gotoBtn, "138113")
end

function MAFHeavenlyDogView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MAFHeavenlyDogView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MAFHeavenlyDogView_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return MAFHeavenlyDogView_ui

