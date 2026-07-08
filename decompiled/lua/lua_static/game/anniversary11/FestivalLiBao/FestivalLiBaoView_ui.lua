----------------------------
-- Author: Elex
-- Date: 2025-06-18 Wednesday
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
local FestivalLiBaoView_ui = class("FestivalLiBaoView_ui")

--#ui propertys


--#function
function FestivalLiBaoView_ui:create(owner, viewType, paramTable)
	local ret = FestivalLiBaoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FestivalLiBaoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalLiBaoView_ui:initLang()
	LabelSmoker:setText(self.m_lbLimit, "9800232")
end

function FestivalLiBaoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalLiBaoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalLiBaoView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function FestivalLiBaoView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function FestivalLiBaoView_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

return FestivalLiBaoView_ui

