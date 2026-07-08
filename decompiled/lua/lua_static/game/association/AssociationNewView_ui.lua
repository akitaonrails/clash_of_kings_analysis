----------------------------
-- Author: Elex
-- Date: 2020-07-02 Thursday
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
local AssociationNewView_ui = class("AssociationNewView_ui")

--#ui propertys


--#function
function AssociationNewView_ui:create(owner, viewType, paramTable)
	local ret = AssociationNewView_ui.new()
	CustomUtility:LoadUi("AssociationNewView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AssociationNewView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9201334")
	LabelSmoker:setText(self.m_lblTitle1, "9201335")
	LabelSmoker:setText(self.m_lblTitle3, "9201341")
	LabelSmoker:setText(self.m_lblTitle2, "9201336")
	LabelSmoker:setText(self.m_lblInputDes1, "9201337")
	LabelSmoker:setText(self.m_lblInputDes2, "9201339")
	LabelSmoker:setText(self.m_lblInputDes3, "9201338")
	LabelSmoker:setText(self.m_lblBindTitle1, "9201336")
	LabelSmoker:setText(self.m_lblBindDes1, "9201337")
	LabelSmoker:setText(self.m_lblBindDes2, "9201338")
	LabelSmoker:setText(self.m_lblBindTitle2, "9201341")
	ButtonSmoker:setText(self.m_chooseBtn, "114049")
	ButtonSmoker:setText(self.m_btnSendCode, "9201351")
	ButtonSmoker:setText(self.m_cancelSubscribe, "9201350")
	ButtonSmoker:setText(self.m_btnBindTel, "9201353")
	ButtonSmoker:setText(self.m_reChooseBtn, "9201282")
end

function AssociationNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AssociationNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AssociationNewView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function AssociationNewView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function AssociationNewView_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

function AssociationNewView_ui:onControlButton47(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton47", pSender, event)
end

function AssociationNewView_ui:onClickSendCodeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSendCodeBtn", pSender, event)
end

function AssociationNewView_ui:onClickChooseTelBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseTelBtn", pSender, event)
end

function AssociationNewView_ui:onClickUserRuleBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUserRuleBtn", pSender, event)
end

function AssociationNewView_ui:onClickCancelSubscribeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancelSubscribeBtn", pSender, event)
end

function AssociationNewView_ui:onClickBindTelBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBindTelBtn", pSender, event)
end

function AssociationNewView_ui:onClickReChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReChooseBtn", pSender, event)
end

function AssociationNewView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listRewardTableView", "game.AllianceActive.AllianceActiveRankRewardCell", 0, 6, "AllianceActiveRankRewardCell")
	TableViewSmoker:createView(self, "m_listTableView1", "game.association.AssociationFavoriteActListCell", 1, 5, "AssociationFavoriteActListCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.association.AssociationFavoriteActListCell", 1, 5, "AssociationFavoriteActListCell")
end

function AssociationNewView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AssociationNewView_ui

