----------------------------
-- Author: Elex
-- Date: 2022-04-24 Sunday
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
local ExpeditionDonateRankView_ui = class("ExpeditionDonateRankView_ui")

--#ui propertys


--#function
function ExpeditionDonateRankView_ui:create(owner, viewType, paramTable)
	local ret = ExpeditionDonateRankView_ui.new()
	CustomUtility:LoadUi("ExpeditionDonateRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ExpeditionDonateRankView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "386005")
	LabelSmoker:setText(self.m_textTitle2, "133114")
	LabelSmoker:setText(self.m_textTitle1, "105384")
end

function ExpeditionDonateRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExpeditionDonateRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ExpeditionDonateRankView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return ExpeditionDonateRankView_ui

