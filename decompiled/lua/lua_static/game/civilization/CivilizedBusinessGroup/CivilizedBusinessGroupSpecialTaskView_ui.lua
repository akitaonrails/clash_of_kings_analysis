----------------------------
-- Author: Elex
-- Date: 2019-12-26 Thursday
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
local CivilizedBusinessGroupSpecialTaskView_ui = class("CivilizedBusinessGroupSpecialTaskView_ui")

--#ui propertys


--#function
function CivilizedBusinessGroupSpecialTaskView_ui:create(owner, viewType, paramTable)
	local ret = CivilizedBusinessGroupSpecialTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CivilizedBusinessGroupSpecialTaksView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizedBusinessGroupSpecialTaskView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "624205")
	ButtonSmoker:setText(self.m_btnGiveUp, "624208")
	ButtonSmoker:setText(self.m_btnGetTask, "624207")
end

function CivilizedBusinessGroupSpecialTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizedBusinessGroupSpecialTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizedBusinessGroupSpecialTaskView_ui:onClickGiveUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGiveUp", pSender, event)
end

function CivilizedBusinessGroupSpecialTaskView_ui:onClickGetTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetTask", pSender, event)
end

function CivilizedBusinessGroupSpecialTaskView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return CivilizedBusinessGroupSpecialTaskView_ui

