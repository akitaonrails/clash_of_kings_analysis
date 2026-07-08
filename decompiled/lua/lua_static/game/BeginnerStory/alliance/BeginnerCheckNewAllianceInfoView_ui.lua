----------------------------
-- Author: Elex
-- Date: 2023-08-31 Thursday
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
local BeginnerCheckNewAllianceInfoView_ui = class("BeginnerCheckNewAllianceInfoView_ui")

--#ui propertys


--#function
function BeginnerCheckNewAllianceInfoView_ui:create(owner, viewType, paramTable)
	local ret = BeginnerCheckNewAllianceInfoView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BeginnerCheckNewAllianceInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BeginnerCheckNewAllianceInfoView_ui:initLang()
end

function BeginnerCheckNewAllianceInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BeginnerCheckNewAllianceInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BeginnerCheckNewAllianceInfoView_ui:onMailClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMailClick", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:onCommentClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCommentClick", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:onMemberClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMemberClick", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:onClickPlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlay", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:oncancelRoll(pSender, event)
	ButtonSmoker:forwardFunction(self, "oncancelRoll", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:onaddRoll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onaddRoll", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:revokeAlliacne(pSender, event)
	ButtonSmoker:forwardFunction(self, "revokeAlliacne", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:applyAlliacne(pSender, event)
	ButtonSmoker:forwardFunction(self, "applyAlliacne", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:joinAlliacne(pSender, event)
	ButtonSmoker:forwardFunction(self, "joinAlliacne", pSender, event)
end

function BeginnerCheckNewAllianceInfoView_ui:applyAlliacne(pSender, event)
	ButtonSmoker:forwardFunction(self, "applyAlliacne", pSender, event)
end

return BeginnerCheckNewAllianceInfoView_ui

