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
local NewServerFirstPayView_ui = class("NewServerFirstPayView_ui")

--#ui propertys


--#function
function NewServerFirstPayView_ui:create(owner, viewType, paramTable)
	local ret = NewServerFirstPayView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("NewServerFirstPayView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewServerFirstPayView_ui:initLang()
end

function NewServerFirstPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewServerFirstPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewServerFirstPayView_ui:onClickPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPreview", pSender, event)
end

function NewServerFirstPayView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function NewServerFirstPayView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function NewServerFirstPayView_ui:onPayBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPayBtnClick", pSender, event)
end

return NewServerFirstPayView_ui

