----------------------------
-- Author: Elex
-- Date: 2025-03-10 Monday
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
local KillBoxView_ui = class("KillBoxView_ui")

--#ui propertys


--#function
function KillBoxView_ui:create(owner, viewType, paramTable)
	local ret = KillBoxView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KillBoxView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KillBoxView_ui:initLang()
	LabelSmoker:setText(self.m_lbHint, "52689911")
end

function KillBoxView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KillBoxView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KillBoxView_ui:onClickBigOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBigOpen", pSender, event)
end

function KillBoxView_ui:onClickGetChest(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetChest", pSender, event)
end

function KillBoxView_ui:onClickOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen", pSender, event)
end

function KillBoxView_ui:onClickOpen1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen1", pSender, event)
end

function KillBoxView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return KillBoxView_ui

