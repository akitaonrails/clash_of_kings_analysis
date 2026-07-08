----------------------------
-- Author: Elex
-- Date: 2026-05-07 Thursday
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
local MailNewRewardView_ui = class("MailNewRewardView_ui")

--#ui propertys


--#function
function MailNewRewardView_ui:create(owner, viewType, paramTable)
	local ret = MailNewRewardView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MailNewRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailNewRewardView_ui:initLang()
	LabelSmoker:setText(self.m_subTitleLabel1, "52793304")
	LabelSmoker:setText(self.m_labelDescTxt2, "52793294")
	LabelSmoker:setText(self.m_labelDescTxt1, "52793293")
	LabelSmoker:setText(self.m_subTitleLabel2, "102139")
	ButtonSmoker:setText(self.btnReward, "164339")
end

function MailNewRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailNewRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailNewRewardView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function MailNewRewardView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function MailNewRewardView_ui:onClickBtnDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDelete", pSender, event)
end

function MailNewRewardView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function MailNewRewardView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

return MailNewRewardView_ui

