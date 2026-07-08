----------------------------
-- Author: Elex
-- Date: 2025-09-01 Monday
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
local NewNavigationReward_ui = class("NewNavigationReward_ui")

--#ui propertys


--#function
function NewNavigationReward_ui:create(owner, viewType, paramTable)
	local ret = NewNavigationReward_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewNavigationReward.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewNavigationReward_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "52226947")
end

function NewNavigationReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewNavigationReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewNavigationReward_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NewNavigationReward_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NewNavigation.NewNavigationRewardCell", 1, 10, "NewNavigationRewardCell")
end

function NewNavigationReward_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewNavigationReward_ui

