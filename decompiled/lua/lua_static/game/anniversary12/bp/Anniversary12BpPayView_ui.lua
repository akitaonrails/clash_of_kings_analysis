----------------------------
-- Author: Elex
-- Date: 2026-06-25 Thursday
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
local Anniversary12BpPayView_ui = class("Anniversary12BpPayView_ui")

--#ui propertys


--#function
function Anniversary12BpPayView_ui:create(owner, viewType, paramTable)
	local ret = Anniversary12BpPayView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("Anniversary12BpPayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary12BpPayView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "177167")
	LabelSmoker:setText(self.m_des1, "177171")
	LabelSmoker:setText(self.m_des2, "177172")
end

function Anniversary12BpPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary12BpPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary12BpPayView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function Anniversary12BpPayView_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

return Anniversary12BpPayView_ui

