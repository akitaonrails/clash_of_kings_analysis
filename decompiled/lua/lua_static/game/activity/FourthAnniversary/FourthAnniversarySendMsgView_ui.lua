----------------------------
-- Author: Elex
-- Date: 2018-09-03 Monday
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
local FourthAnniversarySendMsgView_ui = class("FourthAnniversarySendMsgView_ui")

--#ui propertys


--#function
function FourthAnniversarySendMsgView_ui:create(owner, viewType, paramTable)
	local ret = FourthAnniversarySendMsgView_ui.new()
	CustomUtility:LoadUi("FourthAnniversarySendMsgView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FourthAnniversarySendMsgView_ui:initLang()
end

function FourthAnniversarySendMsgView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FourthAnniversarySendMsgView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FourthAnniversarySendMsgView_ui:onClickUp1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp1", pSender, event)
end

function FourthAnniversarySendMsgView_ui:onClickUp2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp2", pSender, event)
end

function FourthAnniversarySendMsgView_ui:onClickDown(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDown", pSender, event)
end

return FourthAnniversarySendMsgView_ui

