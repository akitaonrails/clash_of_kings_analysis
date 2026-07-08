----------------------------
-- Author: Elex
-- Date: 2019-11-25 Monday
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
local SuperCampRewardCell_ui = class("SuperCampRewardCell_ui")

--#ui propertys


--#function
function SuperCampRewardCell_ui:create(owner, viewType, paramTable)
	local ret = SuperCampRewardCell_ui.new()
	CustomUtility:LoadUi("SuperCampRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SuperCampRewardCell_ui:initLang()
end

function SuperCampRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SuperCampRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SuperCampRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.CivFortress.Barrack.CampIconCell", 0, 6, "CampIconCell")
end

function SuperCampRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SuperCampRewardCell_ui

