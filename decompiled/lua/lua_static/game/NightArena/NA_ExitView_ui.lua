----------------------------
-- Author: Elex
-- Date: 2022-01-14 Friday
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
local NA_ExitView_ui = class("NA_ExitView_ui")

--#ui propertys


--#function
function NA_ExitView_ui:create(owner, viewType, paramTable)
	local ret = NA_ExitView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NA_ExitView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NA_ExitView_ui:initLang()
	ButtonSmoker:setText(self.m_btnQuit, "138061")
end

function NA_ExitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NA_ExitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NA_ExitView_ui:onClickBtnQuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnQuit", pSender, event)
end

return NA_ExitView_ui

