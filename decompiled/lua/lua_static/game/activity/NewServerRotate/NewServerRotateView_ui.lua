----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local NewServerRotateView_ui = class("NewServerRotateView_ui")

--#ui propertys


--#function
function NewServerRotateView_ui:create(owner, viewType, paramTable)
	local ret = NewServerRotateView_ui.new()
	CustomUtility:LoadUi("NewServerRotateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewServerRotateView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF104, "113862")
	LabelSmoker:setText(self.m_lb1, "140457")
	LabelSmoker:setText(self.m_lbFree, "103672")
	LabelSmoker:setText(self.m_lb2, "140458")
end

function NewServerRotateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewServerRotateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewServerRotateView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function NewServerRotateView_ui:onClickRate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRate", pSender, event)
end

function NewServerRotateView_ui:onClickBtnRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRank", pSender, event)
end

function NewServerRotateView_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

function NewServerRotateView_ui:onClickBtnOne(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOne", pSender, event)
end

function NewServerRotateView_ui:onClickBtnTen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTen", pSender, event)
end

return NewServerRotateView_ui

