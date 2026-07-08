----------------------------
-- Author: Elex
-- Date: 2021-05-20 Thursday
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
local WorldCraftRewardView_ui = class("WorldCraftRewardView_ui")

--#ui propertys


--#function
function WorldCraftRewardView_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftRewardView_ui.new()
	CustomUtility:LoadUi("WorldCraftRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftRewardView_ui:initLang()
	ButtonSmoker:setText(self.m_btnHigh, "45000241")
	ButtonSmoker:setText(self.m_btnMiddle, "45000242")
	ButtonSmoker:setText(self.m_btnLow, "45000243")
end

function WorldCraftRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftRewardView_ui:onBtnHighClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnHighClick", pSender, event)
end

function WorldCraftRewardView_ui:onBtnMiddleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnMiddleClick", pSender, event)
end

function WorldCraftRewardView_ui:onBtnLowClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLowClick", pSender, event)
end

function WorldCraftRewardView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return WorldCraftRewardView_ui

