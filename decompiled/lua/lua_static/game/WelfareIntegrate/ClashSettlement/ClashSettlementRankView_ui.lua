----------------------------
-- Author: Elex
-- Date: 2025-07-04 Friday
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
local ClashSettlementRankView_ui = class("ClashSettlementRankView_ui")

--#ui propertys


--#function
function ClashSettlementRankView_ui:create(owner, viewType, paramTable)
	local ret = ClashSettlementRankView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ClashSettlementRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ClashSettlementRankView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitleName, "171031")
	LabelSmoker:setText(self.m_lbTitleScore, "4511035")
	LabelSmoker:setText(self.m_labelTitle, "108100")
	LabelSmoker:setText(self.m_lbListTip, "170042")
end

function ClashSettlementRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ClashSettlementRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ClashSettlementRankView_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function ClashSettlementRankView_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function ClashSettlementRankView_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function ClashSettlementRankView_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function ClashSettlementRankView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function ClashSettlementRankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return ClashSettlementRankView_ui

