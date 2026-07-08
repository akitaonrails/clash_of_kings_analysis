----------------------------
-- Author: Elex
-- Date: 2023-03-10 Friday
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
local AncestorsBlessingView_ui = class("AncestorsBlessingView_ui")

--#ui propertys


--#function
function AncestorsBlessingView_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AncestorsBlessingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestorsBlessingView_ui:initLang()
	LabelSmoker:setText(self.m_lblCost, "623057")
	LabelSmoker:setText(self.m_lblTime, "623057")
	LabelSmoker:setText(self.m_lblLeft, "623071")
	LabelSmoker:setText(self.m_lblOrganize, "623072")
	LabelSmoker:setText(self.m_lblRight, "623073")
	LabelSmoker:setText(self.m_titleTxt, "623075")
	LabelSmoker:setText(self.m_lblDes, "623082")
	LabelSmoker:setText(self.m_lblDes1, "623082")
	ButtonSmoker:setText(self.m_btnCheckReward, "624939")
	ButtonSmoker:setText(self.m_btnFindReward, "624938")
	ButtonSmoker:setText(self.m_btnAllRwd, "164205")
end

function AncestorsBlessingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestorsBlessingView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function AncestorsBlessingView_ui:onClickBtnCheckReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCheckReward", pSender, event)
end

function AncestorsBlessingView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function AncestorsBlessingView_ui:onBtnCenter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCenter", pSender, event)
end

function AncestorsBlessingView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function AncestorsBlessingView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AncestorsBlessingView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AncestorsBlessingView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function AncestorsBlessingView_ui:onClickAllReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllReward", pSender, event)
end

function AncestorsBlessingView_ui:onClickBtnFindReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFindReward", pSender, event)
end

function AncestorsBlessingView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.Blessing.AncestorsBlessingCell", 1, 0, "AncestorsBlessingCell")
end

function AncestorsBlessingView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestorsBlessingView_ui

