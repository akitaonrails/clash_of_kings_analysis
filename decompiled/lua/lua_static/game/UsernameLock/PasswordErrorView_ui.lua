----------------------------
-- Author: Elex
-- Date: 2017-10-13 Friday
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
local PasswordErrorView_ui = class("PasswordErrorView_ui")

--#ui propertys


--#function
function PasswordErrorView_ui:create(owner, viewType)
	local ret = PasswordErrorView_ui.new()
	CustomUtility:LoadUi("PasswordErrorView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PasswordErrorView_ui:initLang()
end

function PasswordErrorView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PasswordErrorView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PasswordErrorView_ui:onForgetBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onForgetBtnClick", pSender, event)
end

function PasswordErrorView_ui:onAgainBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAgainBtnClick", pSender, event)
end

return PasswordErrorView_ui

