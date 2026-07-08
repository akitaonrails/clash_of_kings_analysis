----------------------------
-- Author: Elex
-- Date: 2021-10-13 Wednesday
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
local AncestorsBlessingCell_ui = class("AncestorsBlessingCell_ui")

--#ui propertys


--#function
function AncestorsBlessingCell_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingCell_ui.new()
	CustomUtility:LoadUi("AncestorsBlessingCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestorsBlessingCell_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel2, "160022")
	LabelSmoker:setText(self.m_lblGet1, "164234")
	LabelSmoker:setText(self.m_lblGet2, "164234")
	LabelSmoker:setText(self.m_lblGet3, "164234")
end

function AncestorsBlessingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestorsBlessingCell_ui:onClickBtnGet1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet1", pSender, event)
end

function AncestorsBlessingCell_ui:onClickBtnGet2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet2", pSender, event)
end

function AncestorsBlessingCell_ui:onClickBtnGet3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet3", pSender, event)
end

function AncestorsBlessingCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.civilization.Blessing.AncestorsBlessingRewardCell", 0, 10, "AncestorsBlessingRewardCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.civilization.Blessing.AncestorsBlessingRewardCell", 0, 10, "AncestorsBlessingRewardCell")
	TableViewSmoker:createView(self, "m_listTableView3", "game.civilization.Blessing.AncestorsBlessingRewardCell", 0, 10, "AncestorsBlessingRewardCell")
end

function AncestorsBlessingCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestorsBlessingCell_ui

