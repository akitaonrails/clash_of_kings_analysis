----------------------------
-- Author: Elex
-- Date: 2018-05-29 Tuesday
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
local DragonAdvancedStageView_ui = class("DragonAdvancedStageView_ui")

--#ui propertys


--#function
function DragonAdvancedStageView_ui:create(owner, viewType)
	local ret = DragonAdvancedStageView_ui.new()
	CustomUtility:LoadUi("DragonAdvancedStageView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonAdvancedStageView_ui:initLang()
end

function DragonAdvancedStageView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonAdvancedStageView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonAdvancedStageView_ui:onUpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpButtonClick", pSender, event)
end

function DragonAdvancedStageView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NewDragon.DragonAdvancedStageCell", 1, 4, "DragonAdvancedStageCell")
end

function DragonAdvancedStageView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonAdvancedStageView_ui

