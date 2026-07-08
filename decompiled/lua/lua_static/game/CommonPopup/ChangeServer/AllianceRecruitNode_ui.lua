----------------------------
-- Author: Elex
-- Date: 2019-02-26 Tuesday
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
local AllianceRecruitNode_ui = class("AllianceRecruitNode_ui")

--#ui propertys


--#function
function AllianceRecruitNode_ui:create(owner, viewType, paramTable)
	local ret = AllianceRecruitNode_ui.new()
	CustomUtility:LoadUi("AllianceRecruitNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceRecruitNode_ui:initLang()
end

function AllianceRecruitNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceRecruitNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceRecruitNode_ui:onClickBtnRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefresh", pSender, event)
end

function AllianceRecruitNode_ui:onClickBtnSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSearch", pSender, event)
end

function AllianceRecruitNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.CommonPopup.ChangeServer.ChangeServerApplyCell", 1, 5, "ChangeServerApplyCell")
end

function AllianceRecruitNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceRecruitNode_ui

