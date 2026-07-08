----------------------------
-- Author: Elex
-- Date: 2021-01-21 Thursday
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
local SetupUsernameLockView_ui = class("SetupUsernameLockView_ui")

--#ui propertys


--#function
function SetupUsernameLockView_ui:create(owner, viewType, paramTable)
	local ret = SetupUsernameLockView_ui.new()
	CustomUtility:LoadUi("SetupUsernameLockView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SetupUsernameLockView_ui:initLang()
end

function SetupUsernameLockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SetupUsernameLockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SetupUsernameLockView_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function SetupUsernameLockView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function SetupUsernameLockView_ui:onSendClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSendClick", pSender, event)
end

function SetupUsernameLockView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

return SetupUsernameLockView_ui

