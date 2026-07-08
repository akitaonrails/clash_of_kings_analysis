----------------------------
-- Author: Elex
-- Date: 2017-10-17 Tuesday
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
local ChangeUsernameLockView_ui = class("ChangeUsernameLockView_ui")

--#ui propertys


--#function
function ChangeUsernameLockView_ui:create(owner, viewType)
	local ret = ChangeUsernameLockView_ui.new()
	CustomUtility:LoadUi("ChangeUsernameLockView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeUsernameLockView_ui:initLang()
end

function ChangeUsernameLockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeUsernameLockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeUsernameLockView_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function ChangeUsernameLockView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function ChangeUsernameLockView_ui:onSendClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSendClick", pSender, event)
end

return ChangeUsernameLockView_ui

