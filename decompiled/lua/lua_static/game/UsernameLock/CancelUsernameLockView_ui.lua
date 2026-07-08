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
local CancelUsernameLockView_ui = class("CancelUsernameLockView_ui")

--#ui propertys


--#function
function CancelUsernameLockView_ui:create(owner, viewType)
	local ret = CancelUsernameLockView_ui.new()
	CustomUtility:LoadUi("CancelUsernameLockView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CancelUsernameLockView_ui:initLang()
end

function CancelUsernameLockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CancelUsernameLockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CancelUsernameLockView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function CancelUsernameLockView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return CancelUsernameLockView_ui

