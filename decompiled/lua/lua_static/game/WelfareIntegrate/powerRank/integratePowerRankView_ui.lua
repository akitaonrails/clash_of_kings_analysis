----------------------------
-- Author: Elex
-- Date: 2026-03-06 Friday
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
local integratePowerRankView_ui = class("integratePowerRankView_ui")

--#ui propertys


--#function
function integratePowerRankView_ui:create(owner, viewType, paramTable)
	local ret = integratePowerRankView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("integratePowerRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integratePowerRankView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF20, "663514")
	MarqueeSmoker:setText(self.m_labelTab1, "663512")
	MarqueeSmoker:setText(self.m_labelTab2, "663513")
end

function integratePowerRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integratePowerRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integratePowerRankView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function integratePowerRankView_ui:onClickBtnTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab1", pSender, event)
end

function integratePowerRankView_ui:onClickBtnTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab2", pSender, event)
end

function integratePowerRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.WelfareIntegrate.powerRank.integratePowerRankTaskCell", 1, 5, "integratePowerRankTaskCell")
end

function integratePowerRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integratePowerRankView_ui

