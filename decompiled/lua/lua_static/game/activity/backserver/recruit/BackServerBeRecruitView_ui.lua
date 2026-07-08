----------------------------
-- Author: Elex
-- Date: 2023-05-26 Friday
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
local BackServerBeRecruitView_ui = class("BackServerBeRecruitView_ui")

--#ui propertys


--#function
function BackServerBeRecruitView_ui:create(owner, viewType, paramTable)
	local ret = BackServerBeRecruitView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BackServerBeRecruitView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerBeRecruitView_ui:initLang()
end

function BackServerBeRecruitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerBeRecruitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerBeRecruitView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function BackServerBeRecruitView_ui:onActiveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onActiveClick", pSender, event)
end

function BackServerBeRecruitView_ui:onReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnClick", pSender, event)
end

function BackServerBeRecruitView_ui:onOnceGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOnceGetRewardClick", pSender, event)
end

function BackServerBeRecruitView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.activity.backserver.recruit.BackServerBeRecruitRewardCell", 1, 5, "BackServerBeRecruitRewardCell")
end

function BackServerBeRecruitView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerBeRecruitView_ui

