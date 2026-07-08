----------------------------
-- Author: Elex
-- Date: 2023-12-13 Wednesday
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
local PVERecruitmentLogView_ui = class("PVERecruitmentLogView_ui")

--#ui propertys


--#function
function PVERecruitmentLogView_ui:create(owner, viewType, paramTable)
	local ret = PVERecruitmentLogView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PVERecruitmentLogView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVERecruitmentLogView_ui:initLang()
	ButtonSmoker:setText(self.m_btn, "151774")
end

function PVERecruitmentLogView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVERecruitmentLogView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVERecruitmentLogView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return PVERecruitmentLogView_ui

