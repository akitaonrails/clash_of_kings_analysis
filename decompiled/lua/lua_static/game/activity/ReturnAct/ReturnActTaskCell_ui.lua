----------------------------
-- Author: Elex
-- Date: 2022-06-15 Wednesday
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
local ReturnActTaskCell_ui = class("ReturnActTaskCell_ui")

--#ui propertys


--#function
function ReturnActTaskCell_ui:create(owner, viewType, paramTable)
	local ret = ReturnActTaskCell_ui.new()
	CustomUtility:LoadUi("ReturnActTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ReturnActTaskCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnReward, "9480101")
	ButtonSmoker:setText(self.m_btnGo, "164952")
end

function ReturnActTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReturnActTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReturnActTaskCell_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function ReturnActTaskCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function ReturnActTaskCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbReward", "game.activity.ReturnAct.ReturnActRewardCell", 0, 4, "ReturnActRewardCell")
end

function ReturnActTaskCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ReturnActTaskCell_ui

