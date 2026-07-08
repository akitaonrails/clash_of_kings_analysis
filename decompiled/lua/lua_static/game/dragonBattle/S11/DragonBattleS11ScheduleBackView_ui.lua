----------------------------
-- Author: Elex
-- Date: 2023-11-29 Wednesday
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
local DragonBattleS11ScheduleBackView_ui = class("DragonBattleS11ScheduleBackView_ui")

--#ui propertys


--#function
function DragonBattleS11ScheduleBackView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11ScheduleBackView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11ScheduleBackView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11ScheduleBackView_ui:initLang()
	LabelSmoker:setText(self.m_lblDesc, "52525631")
	LabelSmoker:setText(self.m_titleTxt, "10200464")
	ButtonSmoker:setText(self.m_s11GrayBtn, "52525346")
end

function DragonBattleS11ScheduleBackView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11ScheduleBackView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11ScheduleBackView_ui:onClickGrayBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGrayBtn", pSender, event)
end

function DragonBattleS11ScheduleBackView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function DragonBattleS11ScheduleBackView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return DragonBattleS11ScheduleBackView_ui

