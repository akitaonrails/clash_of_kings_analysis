----------------------------
-- Author: Elex
-- Date: 2023-05-12 Friday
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
local PVEBallGameMainView_ui = class("PVEBallGameMainView_ui")

--#ui propertys


--#function
function PVEBallGameMainView_ui:create(owner, viewType, paramTable)
	local ret = PVEBallGameMainView_ui.new()
	CustomUtility:LoadUi("PVEBallGameMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBallGameMainView_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "111604")
	ButtonSmoker:setText(self.m_btnStart, "52045201")
end

function PVEBallGameMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBallGameMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBallGameMainView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function PVEBallGameMainView_ui:onClickBtnStart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnStart", pSender, event)
end

return PVEBallGameMainView_ui

