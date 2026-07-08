----------------------------
-- Author: Elex
-- Date: 2023-06-27 Tuesday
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
local PVERecruitmentCenter_ui = class("PVERecruitmentCenter_ui")

--#ui propertys


--#function
function PVERecruitmentCenter_ui:create(owner, viewType, paramTable)
	local ret = PVERecruitmentCenter_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVERecruitmentCenter.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVERecruitmentCenter_ui:initLang()
end

function PVERecruitmentCenter_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVERecruitmentCenter_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVERecruitmentCenter_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function PVERecruitmentCenter_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function PVERecruitmentCenter_ui:onClickRecruiment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecruiment", pSender, event)
end

return PVERecruitmentCenter_ui

