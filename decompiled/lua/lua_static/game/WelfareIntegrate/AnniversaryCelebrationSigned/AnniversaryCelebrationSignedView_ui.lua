----------------------------
-- Author: Elex
-- Date: 2025-04-02 Wednesday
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
local AnniversaryCelebrationSignedView_ui = class("AnniversaryCelebrationSignedView_ui")

--#ui propertys


--#function
function AnniversaryCelebrationSignedView_ui:create(owner, viewType, paramTable)
	local ret = AnniversaryCelebrationSignedView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AnniversaryCelebrationSignedView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AnniversaryCelebrationSignedView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelActDes, "9461051")
	LabelSmoker:setText(self.m_pLabelRewards, "9441873")
	LabelSmoker:setText(self.m_labelActived, "9461053")
	ButtonSmoker:setText(self.m_btnReward, "9461049")
	ButtonSmoker:setText(self.m_btnCharge, "9461050")
end

function AnniversaryCelebrationSignedView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AnniversaryCelebrationSignedView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AnniversaryCelebrationSignedView_ui:onBtnRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRewardClick", pSender, event)
end

function AnniversaryCelebrationSignedView_ui:onBtnChargeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnChargeClick", pSender, event)
end

function AnniversaryCelebrationSignedView_ui:onBuyBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyBtnClick", pSender, event)
end

function AnniversaryCelebrationSignedView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function AnniversaryCelebrationSignedView_ui:onLostLogin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLostLogin", pSender, event)
end

function AnniversaryCelebrationSignedView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.WelfareIntegrate.AnniversaryCelebrationSigned.AnniversaryCelebrationSignedCell", 1, 10, "AnniversaryCelebrationSignedCell")
end

function AnniversaryCelebrationSignedView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AnniversaryCelebrationSignedView_ui

