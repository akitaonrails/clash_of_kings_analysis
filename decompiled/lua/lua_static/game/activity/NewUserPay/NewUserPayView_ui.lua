----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local NewUserPayView_ui = class("NewUserPayView_ui")

--#ui propertys


--#function
function NewUserPayView_ui:create(owner, viewType, paramTable)
	local ret = NewUserPayView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewUserPayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewUserPayView_ui:initLang()
end

function NewUserPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewUserPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewUserPayView_ui:onNavigatorLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNavigatorLeft", pSender, event)
end

function NewUserPayView_ui:onNavigatorRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNavigatorRight", pSender, event)
end

function NewUserPayView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return NewUserPayView_ui

