----------------------------
-- Author: Elex
-- Date: 2019-01-11 Friday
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
local DuoBaoActivityCell_ui = class("DuoBaoActivityCell_ui")

--#ui propertys


--#function
function DuoBaoActivityCell_ui:create(owner, viewType, paramTable)
	local ret = DuoBaoActivityCell_ui.new()
	CustomUtility:LoadUi("DuoBaoActivityCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DuoBaoActivityCell_ui:initLang()
end

function DuoBaoActivityCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DuoBaoActivityCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DuoBaoActivityCell_ui:onclick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onclick", pSender, event)
end

function DuoBaoActivityCell_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function DuoBaoActivityCell_ui:onclick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onclick", pSender, event)
end

function DuoBaoActivityCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewLiBao", "game.activity.DuoBaoActivity.DuoBaoActivityLiBaoCell", 1, 2, "DuoBaoActivityLiBaoCell")
	TableViewSmoker:createView(self, "m_tableViewReward", "game.activity.DuoBaoActivity.DuoBaoActivityRewardCell", 1, 3, "DuoBaoActivityRewardCell")
end

function DuoBaoActivityCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DuoBaoActivityCell_ui

