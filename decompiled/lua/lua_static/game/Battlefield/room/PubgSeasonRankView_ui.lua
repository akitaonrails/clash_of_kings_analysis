----------------------------
-- Author: Elex
-- Date: 2021-10-11 Monday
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
local PubgSeasonRankView_ui = class("PubgSeasonRankView_ui")

--#ui propertys


--#function
function PubgSeasonRankView_ui:create(owner, viewType, paramTable)
	local ret = PubgSeasonRankView_ui.new()
	CustomUtility:LoadUi("BattlefieldSeasonRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PubgSeasonRankView_ui:initLang()
	ButtonSmoker:setText(self.m_pageBtn1, "52098393")
	ButtonSmoker:setText(self.m_pageBtn2, "52098394")
	ButtonSmoker:setText(self.m_pageBtn3, "52098395")
end

function PubgSeasonRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PubgSeasonRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PubgSeasonRankView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function PubgSeasonRankView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function PubgSeasonRankView_ui:onClickPage3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage3", pSender, event)
end

return PubgSeasonRankView_ui

