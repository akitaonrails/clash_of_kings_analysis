----------------------------
-- Author: Elex
-- Date: 2023-12-14 Thursday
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
local PveEntranceView_ui = class("PveEntranceView_ui")

--#ui propertys


--#function
function PveEntranceView_ui:create(owner, viewType, paramTable)
	local ret = PveEntranceView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PveEntranceView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveEntranceView_ui:initLang()
	LabelSmoker:setText(self.m_timeActTxt2, "52630871")
end

function PveEntranceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveEntranceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveEntranceView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function PveEntranceView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function PveEntranceView_ui:onClickPveTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPveTask", pSender, event)
end

function PveEntranceView_ui:onClickSignUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSignUp", pSender, event)
end

return PveEntranceView_ui

