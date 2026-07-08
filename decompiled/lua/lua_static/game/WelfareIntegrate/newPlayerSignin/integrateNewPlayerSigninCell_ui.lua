----------------------------
-- Author: Elex
-- Date: 2017-10-10 Tuesday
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
local integrateNewPlayerSigninCell_ui = class("integrateNewPlayerSigninCell_ui")

--#ui propertys


--#function
function integrateNewPlayerSigninCell_ui:create(owner, viewType)
	local ret = integrateNewPlayerSigninCell_ui.new()
	CustomUtility:LoadUi("integrateNewPlayerSigninCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateNewPlayerSigninCell_ui:initLang()
end

function integrateNewPlayerSigninCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateNewPlayerSigninCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateNewPlayerSigninCell_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

return integrateNewPlayerSigninCell_ui

