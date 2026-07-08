----------------------------
-- Author: Elex
-- Date: 2023-07-13 Thursday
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
local BackServerRecruitView_ui = class("BackServerRecruitView_ui")

--#ui propertys


--#function
function BackServerRecruitView_ui:create(owner, viewType, paramTable)
	local ret = BackServerRecruitView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BackServerRecruitView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerRecruitView_ui:initLang()
end

function BackServerRecruitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerRecruitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerRecruitView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function BackServerRecruitView_ui:onCopyCode(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCopyCode", pSender, event)
end

function BackServerRecruitView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function BackServerRecruitView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.activity.backserver.recruit.BackServerRecruitPlayerCell", 1, 5, "BackServerRecruitPlayerCell")
end

function BackServerRecruitView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerRecruitView_ui

