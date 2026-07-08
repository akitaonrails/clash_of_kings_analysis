----------------------------
-- Author: Elex
-- Date: 2020-07-28 Tuesday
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
local MyTeamView_ui = class("MyTeamView_ui")

--#ui propertys


--#function
function MyTeamView_ui:create(owner, viewType, paramTable)
	local ret = MyTeamView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftMyTeamView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MyTeamView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000239")
	LabelSmoker:setText(self.m_text1, "45000250")
	LabelSmoker:setText(self.m_pLabelTTF65, "45000317")
	ButtonSmoker:setText(self.m_dimissBtn, "45000320")
	ButtonSmoker:setText(self.m_checkApplyBtn, "45000321")
	ButtonSmoker:setText(self.m_leaveBtn, "45000318")
end

function MyTeamView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MyTeamView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MyTeamView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function MyTeamView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function MyTeamView_ui:onClickDismiss(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDismiss", pSender, event)
end

function MyTeamView_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function MyTeamView_ui:onClickLeave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeave", pSender, event)
end

function MyTeamView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.match.MyTeamCell", 1, 6, "WorldCraftMyTeamCell")
end

function MyTeamView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MyTeamView_ui

