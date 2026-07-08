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
local PVEHitBallMainView_ui = class("PVEHitBallMainView_ui")

--#ui propertys


--#function
function PVEHitBallMainView_ui:create(owner, viewType, paramTable)
	local ret = PVEHitBallMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEHitBallMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEHitBallMainView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "111604")
	LabelSmoker:setText(self.m_lb2, "682084")
	LabelSmoker:setText(self.m_lb3, "4511035")
	ButtonSmoker:setText(self.m_btnGo, "52098311")
end

function PVEHitBallMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEHitBallMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEHitBallMainView_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function PVEHitBallMainView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return PVEHitBallMainView_ui

