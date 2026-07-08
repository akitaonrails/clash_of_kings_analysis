----------------------------
-- Author: Elex
-- Date: 2020-03-10 Tuesday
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
local NeutralLandSetFightTimeView_ui = class("NeutralLandSetFightTimeView_ui")

--#ui propertys


--#function
function NeutralLandSetFightTimeView_ui:create(owner, viewType, paramTable)
	local ret = NeutralLandSetFightTimeView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("NeutralLandSetFightTimeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeutralLandSetFightTimeView_ui:initLang()
	ButtonSmoker:setText(self.m_btnOK, "confirm")
end

function NeutralLandSetFightTimeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeutralLandSetFightTimeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NeutralLandSetFightTimeView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function NeutralLandSetFightTimeView_ui:onClickTime1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime1", pSender, event)
end

function NeutralLandSetFightTimeView_ui:onClickTime2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime2", pSender, event)
end

return NeutralLandSetFightTimeView_ui

