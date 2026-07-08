----------------------------
-- Author: Elex
-- Date: 2018-11-07 Wednesday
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
local KingReturnActAlertView_ui = class("KingReturnActAlertView_ui")

--#ui propertys


--#function
function KingReturnActAlertView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnActAlertView_ui.new()
	CustomUtility:LoadUi("KingReturnActAlertView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnActAlertView_ui:initLang()
end

function KingReturnActAlertView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnActAlertView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnActAlertView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function KingReturnActAlertView_ui:onClickAct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAct", pSender, event)
end

function KingReturnActAlertView_ui:onClickBind(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBind", pSender, event)
end

return KingReturnActAlertView_ui

