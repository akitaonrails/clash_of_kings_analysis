----------------------------
-- Author: Elex
-- Date: 2022-05-18 Wednesday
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
local SeaWarBiddingRuleView_ui = class("SeaWarBiddingRuleView_ui")

--#ui propertys


--#function
function SeaWarBiddingRuleView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarBiddingRuleView_ui.new()
	CustomUtility:LoadUi("SeaWarBiddingRuleView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarBiddingRuleView_ui:initLang()
	ButtonSmoker:setText(self.m_btnInfo, "105384")
	ButtonSmoker:setText(self.m_btnConfirm, "114049")
end

function SeaWarBiddingRuleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarBiddingRuleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarBiddingRuleView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function SeaWarBiddingRuleView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function SeaWarBiddingRuleView_ui:onClickBtnConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnConfirm", pSender, event)
end

return SeaWarBiddingRuleView_ui

