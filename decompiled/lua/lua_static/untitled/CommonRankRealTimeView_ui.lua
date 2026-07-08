----------------------------
-- Author: Elex
-- Date: 2022-12-19 Monday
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
local CommonRankRealTimeView_ui = class("CommonRankRealTimeView_ui")

--#ui propertys


--#function
function CommonRankRealTimeView_ui:create(owner, viewType, paramTable)
	local ret = CommonRankRealTimeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TGKRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CommonRankRealTimeView_ui:initLang()
	ButtonSmoker:setText(self.m_btnReward, "623211")
end

function CommonRankRealTimeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CommonRankRealTimeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CommonRankRealTimeView_ui:onSwitchBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitchBtnClick", pSender, event)
end

function CommonRankRealTimeView_ui:onRefreshButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefreshButtonClick", pSender, event)
end

function CommonRankRealTimeView_ui:onAnonymousClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAnonymousClick", pSender, event)
end

function CommonRankRealTimeView_ui:onSearchButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchButtonClick", pSender, event)
end

function CommonRankRealTimeView_ui:onClickRankReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankReward", pSender, event)
end

return CommonRankRealTimeView_ui

