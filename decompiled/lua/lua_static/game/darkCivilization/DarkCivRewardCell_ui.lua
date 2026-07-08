----------------------------
-- Author: Elex
-- Date: 2020-01-17 Friday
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
local DarkCivRewardCell_ui = class("DarkCivRewardCell_ui")

--#ui propertys


--#function
function DarkCivRewardCell_ui:create(owner, viewType, paramTable)
	local ret = DarkCivRewardCell_ui.new()
	CustomUtility:LoadUi("DarkCivRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DarkCivRewardCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnDis, "9711742")
end

function DarkCivRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DarkCivRewardCell_ui:onClickDis(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDis", pSender, event)
end

function DarkCivRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.CivFortress.Barrack.CampIconCell", 0, 6, "CampIconCell")
end

function DarkCivRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DarkCivRewardCell_ui

