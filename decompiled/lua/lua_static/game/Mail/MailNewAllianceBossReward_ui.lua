----------------------------
-- Author: Elex
-- Date: 2026-04-17 Friday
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
local MailNewAllianceBossReward_ui = class("MailNewAllianceBossReward_ui")

--#ui propertys


--#function
function MailNewAllianceBossReward_ui:create(owner, viewType, paramTable)
	local ret = MailNewAllianceBossReward_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("MailNewAllianceBossReward.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailNewAllianceBossReward_ui:initLang()
	LabelSmoker:setText(self.m_damagPpoints1, "52793294")
	LabelSmoker:setText(self.m_pLabelTTF2, "52793304")
	LabelSmoker:setText(self.m_damagPpoints, "52793293")
	LabelSmoker:setText(self.m_pLabelTTF18, "52793274")
	ButtonSmoker:setText(self.btnReward, "164339")
end

function MailNewAllianceBossReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailNewAllianceBossReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailNewAllianceBossReward_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function MailNewAllianceBossReward_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function MailNewAllianceBossReward_ui:onClickBtnDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDelete", pSender, event)
end

function MailNewAllianceBossReward_ui:onClickBtnDrawCode(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDrawCode", pSender, event)
end

function MailNewAllianceBossReward_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function MailNewAllianceBossReward_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

return MailNewAllianceBossReward_ui

