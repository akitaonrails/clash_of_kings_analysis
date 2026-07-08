----------------------------
-- Author: Elex
-- Date: 2021-11-11 Thursday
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
local HeroAwakenTrialGetRewardView_ui = class("HeroAwakenTrialGetRewardView_ui")

--#ui propertys


--#function
function HeroAwakenTrialGetRewardView_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakenTrialGetRewardView_ui.new()
	CustomUtility:LoadUi("HeroAwakenTrialGetRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroAwakenTrialGetRewardView_ui:initLang()
	LabelSmoker:setText(self.m_Title, "683582")
	LabelSmoker:setText(self.m_lblDes1, "683527")
	LabelSmoker:setText(self.m_lblDes2, "683584")
	ButtonSmoker:setText(self.m_btnGetReward, "101313")
end

function HeroAwakenTrialGetRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakenTrialGetRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroAwakenTrialGetRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HeroAwakenTrialGetRewardView_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

return HeroAwakenTrialGetRewardView_ui

