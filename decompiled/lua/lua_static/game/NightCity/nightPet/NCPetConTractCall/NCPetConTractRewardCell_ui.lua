----------------------------
-- Author: Elex
-- Date: 2021-08-27 Friday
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
local NCPetConTractRewardCell_ui = class("NCPetConTractRewardCell_ui")

--#ui propertys


--#function
function NCPetConTractRewardCell_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractRewardCell_ui.new()
	CustomUtility:LoadUi("NCPetConTractRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetConTractRewardCell_ui:initLang()
end

function NCPetConTractRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetConTractRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbReward", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function NCPetConTractRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetConTractRewardCell_ui

