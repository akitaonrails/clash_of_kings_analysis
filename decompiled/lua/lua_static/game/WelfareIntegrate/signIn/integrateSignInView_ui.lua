----------------------------
-- Author: Elex
-- Date: 2020-04-14 Tuesday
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
local integrateSignInView_ui = class("integrateSignInView_ui")

--#ui propertys


--#function
function integrateSignInView_ui:create(owner, viewType, paramTable)
	local ret = integrateSignInView_ui.new()
	CustomUtility:LoadUi("integrateSignInView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateSignInView_ui:initLang()
end

function integrateSignInView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateSignInView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateSignInView_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

function integrateSignInView_ui:onBtnLostSignIn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLostSignIn", pSender, event)
end

return integrateSignInView_ui

