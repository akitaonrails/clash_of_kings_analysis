----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local KingsJourneyView_ui = class("KingsJourneyView_ui")

--#ui propertys


--#function
function KingsJourneyView_ui:create(owner, viewType, paramTable)
	local ret = KingsJourneyView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingsJourneyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingsJourneyView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF30, "9461127")
	ButtonSmoker:setText(self.m_pControlButton27, "52665559")
end

function KingsJourneyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingsJourneyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingsJourneyView_ui:onGetRewardAllLight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardAllLight", pSender, event)
end

function KingsJourneyView_ui:onDescribe(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDescribe", pSender, event)
end

function KingsJourneyView_ui:onRewardInfoView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardInfoView", pSender, event)
end

function KingsJourneyView_ui:onClockin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClockin", pSender, event)
end

function KingsJourneyView_ui:onRSignature(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRSignature", pSender, event)
end

return KingsJourneyView_ui

