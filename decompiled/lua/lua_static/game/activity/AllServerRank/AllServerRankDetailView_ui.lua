----------------------------
-- Author: Elex
-- Date: 2018-05-02 Wednesday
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
local AllServerRankDetailView_ui = class("AllServerRankDetailView_ui")

--#ui propertys


--#function
function AllServerRankDetailView_ui:create(owner, viewType, paramTable)
	local ret = AllServerRankDetailView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AllServerRankDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllServerRankDetailView_ui:initLang()
end

function AllServerRankDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllServerRankDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllServerRankDetailView_ui:onClickPicBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn1", pSender, event)
end

function AllServerRankDetailView_ui:onClickPicBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn2", pSender, event)
end

function AllServerRankDetailView_ui:onClickPicBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn3", pSender, event)
end

function AllServerRankDetailView_ui:onHideButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHideButtonClick", pSender, event)
end

function AllServerRankDetailView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function AllServerRankDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.AllServerRank.AllServerRankDetailCell", 1, 50, "AllServerRankDetailCell")
end

function AllServerRankDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllServerRankDetailView_ui

