----------------------------
-- Author: Elex
-- Date: 2024-12-31 Tuesday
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
local FestivalLanternRewardView_ui = class("FestivalLanternRewardView_ui")

--#ui propertys


--#function
function FestivalLanternRewardView_ui:create(owner, viewType, paramTable)
	local ret = FestivalLanternRewardView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FestivalLanternRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalLanternRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "350406")
end

function FestivalLanternRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalLanternRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalLanternRewardView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function FestivalLanternRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return FestivalLanternRewardView_ui

