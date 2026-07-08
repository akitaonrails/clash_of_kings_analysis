----------------------------
-- Author: Elex
-- Date: 2021-06-16 Wednesday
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
local WishTreeTaskCell_ui = class("WishTreeTaskCell_ui")

--#ui propertys


--#function
function WishTreeTaskCell_ui:create(owner, viewType, paramTable)
	local ret = WishTreeTaskCell_ui.new()
	CustomUtility:LoadUi("WishTreeTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WishTreeTaskCell_ui:initLang()
end

function WishTreeTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WishTreeTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WishTreeTaskCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function WishTreeTaskCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function WishTreeTaskCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WishTreeTaskCell_ui

