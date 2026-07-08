----------------------------
-- Author: Elex
-- Date: 2023-05-25 Thursday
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
local BackServerRecruitRewardView_ui = class("BackServerRecruitRewardView_ui")

--#ui propertys


--#function
function BackServerRecruitRewardView_ui:create(owner, viewType, paramTable)
	local ret = BackServerRecruitRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BackServerRecruitRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerRecruitRewardView_ui:initLang()
end

function BackServerRecruitRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerRecruitRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerRecruitRewardView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function BackServerRecruitRewardView_ui:onOnceGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOnceGetRewardClick", pSender, event)
end

function BackServerRecruitRewardView_ui:onReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnClick", pSender, event)
end

function BackServerRecruitRewardView_ui:onTabClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick1", pSender, event)
end

function BackServerRecruitRewardView_ui:onTabClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick2", pSender, event)
end

function BackServerRecruitRewardView_ui:onTabClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick3", pSender, event)
end

function BackServerRecruitRewardView_ui:onTabClick4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick4", pSender, event)
end

function BackServerRecruitRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.activity.backserver.recruit.BackServerRecruitRewardPageCell", 1, 5, "BackServerRecruitRewardPageCell")
end

function BackServerRecruitRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerRecruitRewardView_ui

