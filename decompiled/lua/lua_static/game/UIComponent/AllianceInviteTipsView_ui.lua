----------------------------
-- Author: Elex
-- Date: 2020-04-29 Wednesday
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
local AllianceInviteTipsView_ui = class("AllianceInviteTipsView_ui")

--#ui propertys


--#function
function AllianceInviteTipsView_ui:create(owner, viewType, paramTable)
	local ret = AllianceInviteTipsView_ui.new()
	CustomUtility:LoadUi("AllianceInviteTipsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceInviteTipsView_ui:initLang()
end

function AllianceInviteTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceInviteTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceInviteTipsView_ui:onOKBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOKBtnClick", pSender, event)
end

function AllianceInviteTipsView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return AllianceInviteTipsView_ui

